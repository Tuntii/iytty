# Which part of a start costs what: each left out by turns, in an order that turns too.
. "$PSScriptRoot\lib.ps1"
$new = "$PWD\iytty_new.exe"; $old = "$PWD\iytty_old.exe"
if (-not (Test-Path base)) { git worktree add -q base v0.7.0 }; $a = Start-Process iyi -ArgumentList 'build --release iytty.iyi -o ..\iytty_old.exe' -PassThru -NoNewWindow -WorkingDirectory base; $h_ = $a.Handle; $a.WaitForExit()
New-Item -ItemType Directory -Force "$env:TEMP\none", "$env:TEMP\square\iytty" | Out-Null; "window-radius = 0`ntitle-bar = tabs" | Out-File -Encoding utf8 "$env:TEMP\square\iytty\settings.txt"
$v = 'old', 'new', 'NOPAINT', 'NOSHOW,NOLOOK', 'NOGLASS', 'NORGN', 'NOPAINT,NOSHOW,NOLOOK,NOGLASS,NORGN'
$n = $v.Count; $o = @{}; $at = @{}
function With([string]$x, [scriptblock]$do) { $on = @($x -split ',' | Where-Object { $_ -cmatch '^NO' }); foreach ($z in $on) { Set-Item "env:$z" 1 }; & $do; foreach ($z in $on) { Remove-Item "env:$z" } }
foreach ($x in $v) { $o[$x] = New-Object 'System.Collections.Generic.List[double]'; $e = if ($x -eq 'old') { $old } else { $new }; With $x { $at[$x] = [M]::Where($e, 'cmd.exe /k prompt $g$g$g$g$g', "$env:TEMP\none") } }
foreach ($i in 0..41) { foreach ($k in 0..($n - 1)) { $x = $v[($i + $k) % $n]; $e = if ($x -eq 'old') { $old } else { $new }; With $x { $o[$x].Add([M]::OpenAt($e, 'cmd.exe /k prompt $g$g$g$g$g', "$env:TEMP\none", $at[$x][0], $at[$x][1])) }; [M]::Kill() } }
foreach ($x in $v) { "typed to the prompt, ${x}: $([M]::Say($o[$x]))" }
