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
Open-It 'cmd.exe /k chcp 65001 >nul & prompt $g$s' ''
function Quiet { $q = Get-Process -Id $p.Id; foreach ($i in 1..40) { $c = $q.TotalProcessorTime.TotalMilliseconds; Rest 500; $q.Refresh(); if ($q.TotalProcessorTime.TotalMilliseconds - $c -lt 16) { return } } }
function Tell([string]$what) { $q = Get-Process -Id $p.Id; "typed $what`: $([Math]::Round($q.PrivateMemorySize64 / 1MB, 1)) MB, handles $($q.HandleCount), gdi $([U.G]::GetGuiResources($q.Handle, 0)), user $([U.G]::GetGuiResources($q.Handle, 1)), threads $($q.Threads.Count), CPU $([Math]::Round($q.TotalProcessorTime.TotalSeconds, 1)) s" }
Tell 'at first'
$stop = [Diagnostics.Stopwatch]::StartNew(); $round = 0
while ($stop.Elapsed.TotalMinutes -lt 7) {
  $round++
  Say-It "type `"$file`"" 1500
  foreach ($i in 1..6) { [M]::SetWindowPos($h, [IntPtr]::Zero, 0, 0, 700 + 60 * ($i % 5), 400 + 40 * ($i % 4), 0x16) | Out-Null; Rest 60 }
  foreach ($i in 1..3) { [M]::Press(0x11, 0x10, 0x54); Rest 900 }
  Say-It "type `"$file`"" 200; [M]::Press(0x11, 0x09); Rest 100; [M]::Press(0x11, 0x09); Rest 200
  foreach ($i in 1..3) { [M]::Press(0x11, 0x12, 0x39); Rest 100; [M]::Press(0x11, 0x10, 0x57); Rest 500 }
  Save-Settings "font-size = $(10 + $round % 4)`ntitle-height = $(40 + $round % 5)"
  if ($p.HasExited) { "FAIL it is gone in round $round`: $($p.ExitCode)"; exit 1 }
  if ($round % 3 -eq 0) { Quiet; Tell "round $round" }
}
Quiet; Tell "round $round, the last"
Say-It 'cls'; Shot 'k-after'
$c = [M]::Cursor($h); Check 'it still answers' ($null -ne $c) 'True'
$q = Get-Process -Id $p.Id; $before = $q.TotalProcessorTime.TotalMilliseconds; Rest 5000; $q.Refresh(); "idle: $($q.TotalProcessorTime.TotalMilliseconds - $before) ms of CPU in 5 s"
Close-It
"$bad failed"; exit $bad
