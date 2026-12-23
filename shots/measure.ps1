param($part)
. "$PSScriptRoot\lib.ps1"
New-Item -ItemType Directory -Force "$env:TEMP\clear\iytty", "$env:TEMP\none" | Out-Null
"background-opacity = 0.85`nbackground-blur = on" | Out-File -Encoding utf8 "$env:TEMP\clear\iytty\settings.txt"
$exe = @{ old = "$PWD\iytty_old.exe"; new = "$PWD\iytty_new.exe"; clear = "$PWD\iytty_new.exe" }
$data = @{ old = "$env:TEMP\none"; new = "$env:TEMP\none"; clear = "$env:TEMP\clear" }
$which = 'old', 'new', 'clear'
$t = @{}; foreach ($w in $which) { $t[$w] = New-Object 'System.Collections.Generic.List[double]' }
if ($part -eq 'window') {
foreach ($i in 1..40) { foreach ($w in $which) { $t[$w].Add([M]::Exit($exe[$w], $data[$w])) } }
foreach ($w in $which) { "cmd /c exit, ${w}: $([M]::Say($t[$w]))"; $t[$w].Clear() }
$at = @{}; foreach ($w in $which) { $at[$w] = [M]::Where($exe[$w], 'cmd.exe /k prompt $g$g$g$g$g', $data[$w]) }
foreach ($i in 0..29) { foreach ($k in 0..2) { $w = $which[($i + $k) % 3]; $t[$w].Add([M]::OpenAt($exe[$w], 'cmd.exe /k prompt $g$g$g$g$g', $data[$w], $at[$w][0], $at[$w][1])); [M]::Kill() } }
foreach ($w in $which) { "to cmd's prompt, ${w}: $([M]::Say($t[$w]))"; $t[$w].Clear() }
foreach ($i in 1..3) { foreach ($w in $which) { [M]::Open($exe[$w], 'cmd.exe /k prompt $g$g$g$g$g', $data[$w]) | Out-Null; Start-Sleep 2; if ($i -eq 1) { "idle, ${w}: $([M]::Memory())" }; $t[$w].AddRange([M]::Keys(100)); if ([M]::Why) { [M]::Why; [M]::Shot("$out\why-$w-$i.png", 0, 0, 1400, 900); [M]::Why = '' }; if ($i -eq 1) { "typed, ${w}: $([M]::Memory())" }; [M]::Kill() } }
foreach ($w in $which) { "a key to its letter, ${w}: $([M]::Say($t[$w]))"; $t[$w].Clear() }
}
if ($part -eq 'output') {
$line = 'a line of a log that is as long as most of them are, with a number at its end '
[IO.File]::WriteAllText("$PWD\big.txt", ((1..50000 | ForEach-Object { "$line$_" }) -join "`r`n"))
foreach ($i in 1..5) { foreach ($w in $which) { $s = [Diagnostics.Stopwatch]::StartNew(); [M]::Start($exe[$w], 'cmd.exe /c type big.txt', $data[$w], $null).WaitForExit(); $t[$w].Add($s.Elapsed.TotalMilliseconds) } }
foreach ($w in $which) { "type of 50,000 lines, ${w}: $([M]::Say($t[$w]))"; $t[$w].Clear() }
}
if ($part -eq 'core') {
foreach ($i in 1..3) { foreach ($w in 'old', 'new') { "core ${w}: " + ((& ".\core_$w.exe" | Select-String '^\| (.+?) \| (\d+) \|$' | ForEach-Object { $_.Matches[0].Groups[2].Value }) -join ' '); "render ${w}: " + ((& ".\render_$w.exe") -join ' / ') } }
}
