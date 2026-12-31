$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory out | Out-Null
$e = [char]27
$c = "$e[36m"; $k = "$e[35m"; $g = "$e[32m"; $d = "$e[90m"; $o = "$e[m"
$lines = "$d// the same text, the same font$o", '',
  "${k}const$o even = (n) ${c}=>$o n % 2 ${c}===$o 0;",
  "${k}if$o (a ${c}!=$o b ${c}&&$o b ${c}>=$o c ${c}||$o c ${c}<=$o d) ${k}return$o x${c}->$o" + 'next;',
  "list ${c}|>$o map(f) ${c}|>$o sum   a ${c}<-$o b   x ${c}:=$o 1   n${c}++$o   ${c}<!--$o x ${c}-->$o",
  "$d/* 0xFF */$o  $g`"https://www.example.com`"$o  a ${c}!==$o b  a ${c}==>$o b",
  '', "$e[1mbold:   => != === -> |> <= >= && ||$o", "$e[3mitalic: => != === -> |> <= >= && ||$o",
  "two colours: $e[36m=$e[31m>$o   long: ---------------> <=======>", "cursor in it: a => b$e[4D"
[IO.File]::WriteAllText("$PWD\show.txt", ($lines -join "`r`n"))
foreach ($v in 'base', 'trial') { foreach ($f in 'Cascadia Code', 'Fira Code', 'JetBrains Mono', 'Hasklig', 'Cascadia Mono') {
  "OUT shot $v $f " + (& "v\v-$v\trial.exe" "$f`nfont-size = 16" show.txt 62 12 "out\$($f -replace ' ')-$v.png" | Out-String).Trim() } }
# Texts: source, signs everywhere, and a program's file printed: bytes nobody meant as text.
$src = Get-ChildItem iytty -Recurse -Filter *.iyi | ForEach-Object { Get-Content $_ }; $src | Out-File -Encoding utf8NoBOM source.txt
$r = [Random]::new(1); $s = '!"#$%&()*+,-./:;<=>?@[\]^_`{|}~'
1..2000 | ForEach-Object { -join (1..110 | ForEach-Object { if ($r.Next(4) -eq 0) { ' ' } else { $s[$r.Next($s.Length)] } }) } | Out-File -Encoding utf8NoBOM signs.txt
1..2000 | ForEach-Object { -join (1..110 | ForEach-Object { [char]$r.Next(33, 127) }) } | Out-File -Encoding utf8NoBOM junk.txt
function Turns([string]$what, [int]$n, [scriptblock]$run) {
  $all = @{ base = @(); trial = @() }
  foreach ($i in 1..$n) { foreach ($v in $(if ($i % 2) { 'base', 'trial' } else { 'trial', 'base' })) { $all[$v] += ,@(& $run $v) } }
  foreach ($v in 'base', 'trial') { "OUT $what|$v|" + ((0..($all[$v][0].Count - 1) | ForEach-Object { $k = $_; $c = @($all[$v] | ForEach-Object { [double]$_[$k] } | Sort-Object); '{0} ({1}..{2})' -f $c[[Math]::Floor($c.Count / 2)], $c[0], $c[-1] }) -join ' | ') }
}
"OUT frame: middle us | mean us | reading us"
foreach ($f in 'Cascadia Mono', 'Cascadia Code', 'JetBrains Mono') { foreach ($t in 'source', 'signs', 'junk') {
  Turns "frame $f $t" 5 { param($v) (& "v\v-$v\trial.exe" $f "$t.txt" 120 30 - | Out-String).Trim() -split ' ' | Select-Object -First 3 } } }
$at = "$PWD\a"; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null; $env:APPDATA = $at
"OUT window: start and end ms | then private MB | in RAM MB"
foreach ($f in 'Cascadia Mono', 'Cascadia Code') {
  "font = $f`nupdates = off" | Out-File -Encoding ascii "$at\iytty\settings.txt"
  Turns "start $f" 15 { param($v) (Measure-Command { Start-Process "v\v-$v\iytty.exe" -ArgumentList 'cmd.exe /c rem' -Wait }).TotalMilliseconds.ToString('0.0') }
  Turns "holds $f" 3 { param($v)
    $p = Start-Process "v\v-$v\iytty.exe" -ArgumentList "cmd.exe /k type `"$PWD\source.txt`"" -PassThru; Start-Sleep 3; $p.Refresh()
    [Math]::Round($p.PrivateMemorySize64 / 1MB, 1); [Math]::Round($p.WorkingSet64 / 1MB, 1); $p.Kill(); $p.WaitForExit() }
}
