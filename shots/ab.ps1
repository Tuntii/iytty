# Which part of a start costs what: each left out by turns, in an order that turns too.
. "$PSScriptRoot\lib.ps1"
$new = "$PWD\iytty_new.exe"; $old = "$PWD\iytty_old.exe"
if (-not (Test-Path base)) { git worktree add -q base v0.7.0 }; $a = Start-Process iyi -ArgumentList 'build --release iytty.iyi -o ..\iytty_old.exe' -PassThru -NoNewWindow -WorkingDirectory base; $h_ = $a.Handle; $a.WaitForExit()
New-Item -ItemType Directory -Force "$env:TEMP\none", "$env:TEMP\square\iytty" | Out-Null; "window-radius = 0`ntitle-bar = tabs" | Out-File -Encoding utf8 "$env:TEMP\square\iytty\settings.txt"
$v = @(@('old', $old, '', 'none'), @('new', $new, '', 'none'), @('new, not hidden', $new, 'NOHIDE', 'none'), @('new, no glass', $new, 'NOGLASS', 'none'), @('new, no bar, square', $new, '', 'square'), @('new, none of it', $new, 'NOHIDE,NOGLASS', 'square'))
$n = $v.Count; $t = @{}; $o = @{}; foreach ($x in $v) { $t[$x[0]] = New-Object 'System.Collections.Generic.List[double]'; $o[$x[0]] = New-Object 'System.Collections.Generic.List[double]' }
function With($x, [scriptblock]$do) { foreach ($e in $x[2] -split ',') { if ($e) { Set-Item "env:$e" 1 } }; & $do; foreach ($e in $x[2] -split ',') { if ($e) { Remove-Item "env:$e" } } }
foreach ($i in 0..($n * 8 - 1)) { foreach ($k in 0..($n - 1)) { $x = $v[($i + $k) % $n]; With $x { $t[$x[0]].Add([M]::Exit($x[1], "$env:TEMP\$($x[3])")) } } }
foreach ($x in $v) { "typed cmd /c exit, $($x[0]): $([M]::Say($t[$x[0]]))" }
foreach ($i in 0..($n * 3 - 1)) { foreach ($k in 0..($n - 1)) { $x = $v[($i + $k) % $n]; With $x { $o[$x[0]].Add([M]::Open($x[1], 'cmd.exe /k prompt $g$g$g$g$g', "$env:TEMP\$($x[3])")); [M]::Kill() } } }
foreach ($x in $v) { "typed to the prompt, $($x[0]): $([M]::Say($o[$x[0]]))" }
