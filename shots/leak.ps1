param($part)
. "$PSScriptRoot\lib.ps1"
# Long use in short: floods, sizes, tabs opened and closed, settings saved. What iytty holds after each round should level off.
Add-Type -Name G -Namespace U -MemberDefinition '[DllImport("user32.dll")] public static extern uint GetGuiResources(IntPtr p, uint k);'
function Say-It([string]$s, [int]$ms = 300) { [M]::Type($h, $s); [M]::Press(0x0D); Rest $ms }
$line = 'soak ' + ('çay ocağı 漢字 ' * 6); $file = "$env:TEMP\soak.txt"
$esc = [string][char]27; $text = New-Object Text.StringBuilder
foreach ($i in 1..40000) { [void]$text.Append("$i ${esc}[3$($i % 8)m$line${esc}[0m`r`n") }
[IO.File]::WriteAllText($file, $text.ToString(), (New-Object Text.UTF8Encoding $false))
$env:Path = "C:\Program Files\Git\usr\bin;$env:Path"
Backdrop 'plain'
# In the middle of a flood a tab is asked about first, which is not what is measured there.
Open-It 'cmd.exe /k chcp 65001 >nul & prompt $g$s' $(if ($part -eq 'mid') { 'confirm-close = off' } else { '' })
function Quiet { $q = Get-Process -Id $p.Id; foreach ($i in 1..40) { $c = $q.TotalProcessorTime.TotalMilliseconds; Rest 500; $q.Refresh(); if ($q.TotalProcessorTime.TotalMilliseconds - $c -lt 16) { return } } }
function Tell([string]$what) { $q = Get-Process -Id $p.Id; "typed $what`: $([Math]::Round($q.PrivateMemorySize64 / 1MB, 1)) MB, handles $($q.HandleCount), gdi $([U.G]::GetGuiResources($q.Handle, 0)), user $([U.G]::GetGuiResources($q.Handle, 1)), threads $($q.Threads.Count), CPU $([Math]::Round($q.TotalProcessorTime.TotalSeconds, 1)) s" }
Tell 'at first'
$do = @{
  tab   = { [M]::Press(0x11, 0x10, 0x54); Rest 900; [M]::Press(0x11, 0x10, 0x57); Rest 500 }
  full  = { [M]::Press(0x11, 0x10, 0x54); Rest 900; Say-It "type `"$file`"" 300; Quiet; [M]::Press(0x11, 0x10, 0x57); Rest 500 }
  mid   = { [M]::Press(0x11, 0x10, 0x54); Rest 900; Say-It "type `"$file`"" 250; [M]::Press(0x11, 0x10, 0x57); Rest 700 }
  link  = { $script:k++; $t = New-Object Text.StringBuilder; foreach ($j in 1..4000) { [void]$t.Append("${esc}]8;;https://example.com/$k/$j${esc}\link $j${esc}]8;;${esc}\`r`n") }; [IO.File]::WriteAllText("$file.l", $t.ToString()); Say-It "type `"$file.l`"" 300; Quiet
    [M]::Key(0x11, $false); foreach ($j in 0..30) { [M]::Mouse(160, 100 + 52 + 19 * $j, 0) }; [M]::Key(0x11, $true); Rest 100 }
  ask   = { Say-It "type `"$file`"" 600; [M]::Press(0x11, 0x10, 0x57); Rest 700; [M]::Press(0x1B); Quiet }
  find  = { $script:k++; if ($k -eq 1) { Say-It "type `"$file`"" 300; Quiet; Tell 'the lines are there' }; [M]::Press(0x11, 0x10, 0x46); Rest 100; [M]::Type($h, "line $k"); Rest 150; foreach ($j in 1..5) { [M]::Press(0x0D); Rest 60 }; [M]::Press(0x1B); Rest 200 }
  look  = { $script:k++; Save-Settings "font-size = $(10 + $k % 4)`ntitle-height = $(40 + $k % 5)" }
  sizes = { Say-It "type `"$file`"" 250; foreach ($i in 1..6) { [M]::SetWindowPos($h, [IntPtr]::Zero, 0, 0, 700 + 60 * ($i % 5), 400 + 40 * ($i % 4), 0x16) | Out-Null; Rest 60 }; Quiet }
}
$script:k = 0
foreach ($i in 1..$(if ($part -eq 'find') { 300 } else { 24 })) { & $do[$part]; if ($p.HasExited) { "FAIL it is gone in round $i with $($p.ExitCode)"; Get-Content "$env:APPDATA\iytty\crash.txt" -ErrorAction SilentlyContinue; exit 1 }; if ($i % $(if ($part -eq 'find') { 25 } else { 4 }) -eq 0) { Quiet; Tell "$part $i times" } }
Close-It
"$bad failed"; exit $bad
