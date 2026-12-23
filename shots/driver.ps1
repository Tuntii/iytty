. "$PSScriptRoot\lib.ps1"
# What iytty says if the console driver is another than it knows: the same source, built with one thing about the driver changed.
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
function Build-It([string]$name, [string]$file, [string]$from, [string]$to) {
  $old = [IO.File]::ReadAllText("$PWD\$file"); if (-not $old.Contains($from)) { throw "no $from" }
  [IO.File]::WriteAllText("$PWD\$file", $old.Replace($from, $to)); & iyi build --release iytty.iyi -o "$name.exe" 2>&1 | Select-Object -Last 3; [IO.File]::WriteAllText("$PWD\$file", $old)
}
Build-It 'd-open' 'iytty\win\driver.iyi' 'ConDrv\\Server"' 'ConDrv\\Servant"'
Build-It 'd-command' 'iytty\win\driver.iyi' 'SET_SERVER   = 0x50001F_u32' 'SET_SERVER   = 0x500777_u32'
Build-It 'd-connect' 'iytty\win\host.iyi' 'when CONNECT    then connect' 'when CONNECT    then d.reply(BAD_ANSWER)'
Add-Type -Name B -Namespace U -MemberDefinition '[DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr FindWindowW(string c, string t); [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r); public struct RECT { public int L, T, R, B; } [DllImport("user32.dll")] public static extern IntPtr GetDlgItem(IntPtr h, int i); [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern int GetWindowTextW(IntPtr h, System.Text.StringBuilder s, int n);'
Backdrop 'plain'
foreach ($n in 'd-open', 'd-command', 'd-connect') {
  $p = Start-Process "$PWD\$n.exe" -PassThru; $b = [IntPtr]::Zero
  foreach ($i in 1..100) { $b = [U.B]::FindWindowW('#32770', 'iytty'); if ($b -ne [IntPtr]::Zero) { break }; Rest 100 }
  Check "$n says so" ($b -ne [IntPtr]::Zero) $true
  if ($b -ne [IntPtr]::Zero) {
    [M]::SetForegroundWindow($b) | Out-Null; Rest 500
    $s = New-Object Text.StringBuilder 2000; [void][U.B]::GetWindowTextW([U.B]::GetDlgItem($b, 0xFFFF), $s, 2000); $s.ToString()
    $r = New-Object U.B+RECT; [void][U.B]::GetWindowRect($b, [ref]$r); [M]::Shot("$out\$n.png", $r.L - 20, $r.T - 20, $r.R - $r.L + 40, $r.B - $r.T + 40)
    [M]::Press(0x0D); Check "$n ends" ($p.WaitForExit(5000)) $true; Check "$n fails" $p.ExitCode 1
  }
  if (-not $p.HasExited) { $p.Kill() }
}
"$bad failed"; exit $bad
