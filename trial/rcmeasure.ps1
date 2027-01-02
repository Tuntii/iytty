# The same source, built by both compilers, by turns.
param([string]$Part)
$ErrorActionPreference = 'Stop'
"OUT $((Get-CimInstance Win32_Processor).Name), $((Get-CimInstance Win32_OperatingSystem).Caption)"
function Turns([string]$what, [int]$n, [scriptblock]$run) {
  $all = @{ old = @(); rc1 = @() }
  foreach ($i in 1..$n) { foreach ($v in $(if ($i % 2) { 'old', 'rc1' } else { 'rc1', 'old' })) { $all[$v] += ,@(& $run $v) } }
  foreach ($v in 'old', 'rc1') { "OUT $what|$v|" + ((0..($all[$v][0].Count - 1) | ForEach-Object { $k = $_; $c = @($all[$v] | ForEach-Object { [double]$_[$k] } | Sort-Object); '{0} ({1}..{2})' -f $c[[Math]::Floor($c.Count / 2)], $c[0], $c[-1] }) -join ' | ') }
}
if ($Part -eq 'stream') {
  New-Item -ItemType Directory t | Out-Null; Push-Location t; ..\v\v-old\write.exe 50; Pop-Location
  "OUT MB/s, more is better"
  foreach ($f in Get-ChildItem t\*.txt) { Turns "stream $($f.BaseName)" 7 { param($v) if ((& "v\v-$v\stream.exe" $f.FullName | Out-String) -match '([\d.]+) MB/s') { $Matches[1] } } }
} else {
  Get-ChildItem iytty -Recurse -Filter *.iyi | ForEach-Object { Get-Content $_ } | Out-File -Encoding utf8NoBOM source.txt
  $r = [Random]::new(1); $e = [char]27
  1..2000 | ForEach-Object { -join (1..110 | ForEach-Object { "$e[38;5;$($r.Next(16,256))m" + [char]$r.Next(33, 127) }) } | Out-File -Encoding utf8NoBOM colour.txt
  "OUT frame: middle us | mean us | reading us"
  foreach ($t in 'source', 'colour') { foreach ($s in '120 30', '210 55') { $c, $w = $s -split ' '
    Turns "frame $t $s" 7 { param($v) (& "v\v-$v\trial.exe" 'Cascadia Mono' "$t.txt" $c $w - | Out-String).Trim() -split ' ' | Select-Object -First 3 } } }
  $at = "$PWD\a"; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null; $env:APPDATA = $at
  "updates = off" | Out-File -Encoding ascii "$at\iytty\settings.txt"
  Turns 'start and end ms' 21 { param($v) (Measure-Command { Start-Process "v\v-$v\iytty.exe" -ArgumentList 'cmd.exe /c rem' -Wait }).TotalMilliseconds.ToString('0.0') }
  foreach ($k in 'idle', 'text') { Turns "holds $k, private MB and in RAM" 5 { param($v)
    $p = Start-Process "v\v-$v\iytty.exe" -ArgumentList $(if ($k -eq 'idle') { 'cmd.exe /k rem' } else { "cmd.exe /k type `"$PWD\source.txt`"" }) -PassThru; Start-Sleep 3; $p.Refresh()
    [Math]::Round($p.PrivateMemorySize64 / 1MB, 1); [Math]::Round($p.WorkingSet64 / 1MB, 1); $p.Kill(); $p.WaitForExit() } }
}
