. "$PSScriptRoot\lib.ps1"
# What each kind of use leaves behind once it is over: memory, and CPU while idle. v0.7.0 and now.
function Say-It([string]$s) { [M]::Type($h, $s); [M]::Press(0x0D); Rest 200 }
$line = 'soak ' + ('çay ocağı 漢字 ' * 6); $file = "$env:TEMP\soak.txt"; $esc = [string][char]27; $text = New-Object Text.StringBuilder
foreach ($i in 1..40000) { [void]$text.Append("$i ${esc}[3$($i % 8)m$line${esc}[0m`r`n") }
[IO.File]::WriteAllText($file, $text.ToString(), (New-Object Text.UTF8Encoding $false))
if (-not (Test-Path base)) { git worktree add -q base v0.7.0 }; $a = Start-Process iyi -ArgumentList 'build --release iytty.iyi -o ..\iytty_old.exe' -PassThru -NoNewWindow -WorkingDirectory base; $h_ = $a.Handle; $a.WaitForExit()
Backdrop 'plain'
# Until it has done nothing for half a second.
function Quiet { $q = Get-Process -Id $p.Id; foreach ($i in 1..60) { $c = $q.TotalProcessorTime.TotalMilliseconds; Rest 500; $q.Refresh(); if ($q.TotalProcessorTime.TotalMilliseconds - $c -lt 16) { return }; if ($p.HasExited) { return } } }
function Tell([string]$what) { Quiet; $q = Get-Process -Id $p.Id; $m = $q.PrivateMemorySize64 / 1MB; "typed $e, ${what}: $([Math]::Round($m, 1)) MB, $([Math]::Round($m - $script:mb, 1)) more, handles $($q.HandleCount)"; $script:mb = $m }
foreach ($e in 'old', 'new') {
  $script:mb = 0.0
  Open-It 'cmd.exe /k chcp 65001 >nul & prompt $g$s' '' 'C:\src\iytty' "$PWD\iytty_$e.exe"; Tell 'at first'
  foreach ($k in 1..3) {
    foreach ($i in 1..4) { Say-It "type `"$file`"" }; Tell "round $k, 4 floods"
    foreach ($i in 1..40) { [M]::SetWindowPos($h, [IntPtr]::Zero, 0, 0, 700 + 60 * ($i % 5), 400 + 40 * ($i % 4), 0x16) | Out-Null; Rest 30 }; Tell "round $k, 40 sizes"
    foreach ($i in 1..10) { [M]::Press(0x11, 0x6B); Rest 40 }; foreach ($i in 1..10) { [M]::Press(0x11, 0x6D); Rest 40 }; Tell "round $k, 20 font sizes"
    if ($e -eq 'new') { foreach ($i in 1..6) { [M]::Press(0x11, 0x10, 0x54); Rest 700; [M]::Press(0x11, 0x10, 0x57); Rest 300 }; Tell "round $k, 6 tabs"; foreach ($i in 1..6) { Save-Settings "title-height = $(40 + $i % 5)" }; Tell "round $k, 6 settings" }
  }
  Shot "s-$e"; Close-It
}
"$bad failed"; exit $bad
