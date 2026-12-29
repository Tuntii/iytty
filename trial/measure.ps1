# Measures the variants by turns: frames, reading, and what the real window holds.
# Folders: v\VARIANT\{iytty,trial,stream}.exe, d\ what make.py made, t\ the texts of bench/write.
param([string]$Part)
$ErrorActionPreference = 'Stop'
"$((Get-CimInstance Win32_Processor).Name), $((Get-CimInstance Win32_OperatingSystem).Caption)"
function Middle($a) { $s = @($a | Sort-Object); $s[[Math]::Floor($s.Count / 2)] }
# Runs each variant n times, every other turn in the opposite order. Of each number the block gives:
# middle(least..most).
function Turns([string]$what, [string[]]$variants, [int]$n, [scriptblock]$run) {
  $all = @{}; foreach ($v in $variants) { $all[$v] = New-Object Collections.ArrayList }
  foreach ($i in 1..$n) {
    $order = if ($i % 2) { $variants } else { $variants[($variants.Count - 1)..0] }
    foreach ($v in $order) { [void]$all[$v].Add(@(& $run $v | ForEach-Object { [double]$_ })) }
  }
  foreach ($v in $variants) {
    $row = foreach ($k in 0..($all[$v][0].Count - 1)) {
      $c = @($all[$v] | ForEach-Object { $_[$k] } | Sort-Object)
      '{0}({1}..{2})' -f (Middle $c), $c[0], $c[-1]
    }
    "R|$what|$v|$($row -join '|')"
  }
}
if ($Part -eq 'frames') {
  $cases = @(
    @('mono source', 'Cascadia Mono', 'source.txt', 'base lig pic all'), @('mono colour', 'Cascadia Mono', 'colour.txt', 'base lig pic all'),
    @('code source', 'Cascadia Code', 'source.txt', 'base lig'), @('code signs', 'Cascadia Code', 'signs.txt', 'base lig'), @('code colour', 'Cascadia Code', 'colour.txt', 'base lig'),
    @('mono plot sixel', 'Cascadia Mono', 'plot-sixel.txt', 'base pic'), @('mono noise sixel', 'Cascadia Mono', 'noise-sixel.txt', 'base pic'),
    @('mono plot kitty', 'Cascadia Mono', 'plot-kitty.txt', 'base pic'), @('mono noise kitty', 'Cascadia Mono', 'noise-kitty.txt', 'base pic'))
  # Each: a frame's middle and mean, and reading the file, in microseconds.
  foreach ($c in $cases) { foreach ($size in '120 30', '210 55') {
    $cols, $rows = $size -split ' '
    if ($size -eq '210 55' -and $c[0] -match 'kitty|colour') { continue }
    Turns "$($c[0]) $size" ($c[3] -split ' ') 7 { param($v) (& "v\$v\trial.exe" $c[1] "d\$($c[2])" $cols $rows - | Out-String).Trim() -split ' ' | Select-Object -First 3 }
  } }
}
if ($Part -eq 'stream') {
  foreach ($f in Get-ChildItem t\*.txt) { Turns "stream $($f.BaseName)" @('base', 'lig', 'pic', 'all') 9 { param($v) if ((& "v\$v\stream.exe" $f.FullName | Out-String) -match '([\d.]+) MB/s') { $Matches[1] } } }
}
if ($Part -eq 'memory') {
  $at = "$PWD\a"; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null; $env:APPDATA = $at
  function Holds([string]$v, [string]$font, [string]$file) {
    "font = $font`ncursor-blink = off" | Out-File -Encoding ascii "$at\iytty\settings.txt"
    $what = if ($file) { "cmd.exe /k type `"$PWD\d\$file`"" } else { 'cmd.exe /k rem' }
    $p = Start-Process "v\$v\iytty.exe" -ArgumentList $what -PassThru
    Start-Sleep -Milliseconds 3500; $p.Refresh()
    [Math]::Round($p.PrivateMemorySize64 / 1MB, 1); [Math]::Round($p.WorkingSet64 / 1MB, 1)
    $p.Kill(); $p.WaitForExit()
  }
  Turns 'idle' @('base', 'lig', 'pic', 'all') 7 { param($v) Holds $v 'Cascadia Mono' '' }
  Turns 'code source' @('base', 'lig') 5 { param($v) Holds $v 'Cascadia Code' 'source.txt' }
  Turns 'code signs' @('base', 'lig') 5 { param($v) Holds $v 'Cascadia Code' 'signs.txt' }
  foreach ($f in 'plot-sixel-end', 'plot-kitty-end', 'noise-sixel-20', 'noise-kitty-20') { Turns $f @('base', 'pic') 5 { param($v) Holds $v 'Cascadia Mono' "$f.txt" } }
}
