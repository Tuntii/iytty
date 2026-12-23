. "$PSScriptRoot\lib.ps1"
# v0.8.0 as it was released, next to Windows' own console, by turns.
$ProgressPreference = 'SilentlyContinue'
Invoke-WebRequest -UseBasicParsing https://github.com/Tuntii/iytty/releases/download/v0.8.0/iytty.exe -OutFile "$PWD\rel.exe"
"typed exe $((Get-Item rel.exe).Length) $(& "$PWD\rel.exe" --version)"; $c = Get-CimInstance Win32_Processor; $o = Get-CimInstance Win32_OperatingSystem
"typed machine $($c.Name), $($c.NumberOfLogicalProcessors) threads, $($o.Caption) $($o.Version).$((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').UBR)"
$git = 'C:\Program Files\Git\usr\bin'; $none = "$env:TEMP\none"; New-Item -ItemType Directory -Force $none | Out-Null
$line = 'a line of a log that is as long as most of them are, with a number at its end '
[IO.File]::WriteAllText("$PWD\big.txt", ((1..50000 | ForEach-Object { "$line$_" }) -join "`r`n")); "typed file $((Get-Item big.txt).Length)"
$who = @{ iytty = "$PWD\rel.exe"; windows = "$env:SystemRoot\System32\conhost.exe" }
# As from Start: a console that inherits the runner's pipes shows no window.
function Go([string]$w, [string]$command) { $i = New-Object Diagnostics.ProcessStartInfo $who[$w], $command; $i.UseShellExecute = $true; $i.WorkingDirectory = "$PWD"; [Diagnostics.Process]::Start($i) }
function Turns([string]$what, [int]$n, [string]$command) {
  $t = @{ iytty = New-Object 'System.Collections.Generic.List[double]'; windows = New-Object 'System.Collections.Generic.List[double]' }
  foreach ($i in 0..$n) { foreach ($w in 'iytty', 'windows') { $s = [Diagnostics.Stopwatch]::StartNew(); $q = Go $w $command; if (-not $q.WaitForExit(30000)) { "typed $what, ${w}: hangs"; $q.Kill() }; if ($i) { $t[$w].Add($s.Elapsed.TotalMilliseconds) } } }
  foreach ($w in 'iytty', 'windows') { "typed $what, ${w}: $([M]::Say($t[$w]))" } }
Turns 'cmd /c exit' 40 'cmd.exe /c exit'
Turns 'type' 7 'cmd.exe /c type big.txt'
Turns 'cat' 9 "`"$git\cat.exe`" big.txt"
foreach ($i in 1..3) { foreach ($w in 'iytty', 'windows') {
  $q = Go $w 'cmd.exe /k'; Start-Sleep 4; $q.Refresh(); $a = $q.TotalProcessorTime; Start-Sleep 5; $q.Refresh()
  "typed idle, ${w}: $(($q.PrivateMemorySize64/1MB).ToString('0.0')) MB private, $(($q.WorkingSet64/1MB).ToString('0.0')) MB in RAM, window '$($q.MainWindowTitle)', CPU in 5 s $(($q.TotalProcessorTime - $a).TotalMilliseconds) ms"; Stop-Process -Id $q.Id -Force } }
