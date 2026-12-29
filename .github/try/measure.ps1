param([int]$Runs = 5, [string]$Only = '*')
$app = '--grapheme-width=unicode', '--scrollback-max-bytes=50000000'
(Get-CimInstance Win32_Processor).Name
$exes = Get-ChildItem out\*.exe
$names = $exes | ForEach-Object { $_.BaseName -replace '-\d+$' } | Sort-Object -Unique
'{0,-11}' -f 'MB/s' + -join ($names | ForEach-Object { '{0,22}' -f $_ })
$more = @{}
foreach ($f in Get-ChildItem *.txt | Where-Object BaseName -like $Only) {
  $got = @{}
  foreach ($i in 1..$Runs) {
    foreach ($e in $exes | Sort-Object { Get-Random }) {
      if ($e.BaseName -like 'ghostty*') { $v = if ((cmd /c "`"$($e.FullName)`" +terminal-stream `"--data=$($f.FullName)`" $app 2>&1" | Out-String) -match 'ns (\d+)') { $f.Length / [double]$Matches[1] * 1000 } }
      else {
        $s = & $e.FullName $f.FullName | Out-String
        $v = if ($s -match '([\d.]+) MB/s') { [double]$Matches[1] }
        if ($s -match '(\d+) KB per 1000 lines, ([\d.]+) ms') { $more["$($e.BaseName -replace '-\d+$') $($f.BaseName)"] += , @([double]$Matches[1], [double]$Matches[2]) }
      }
      if ($v) { $got[$e.BaseName] += , $v }
    }
  }
  $line = '{0,-11}' -f $f.BaseName
  foreach ($n in $names) {
    # The middle of the runs for each layout, then the middle, least and most of the layouts.
    $m = @(foreach ($e in $exes | Where-Object { ($_.BaseName -replace '-\d+$') -eq $n }) { $a = @($got[$e.BaseName] | Sort-Object); $a[[Math]::Floor($a.Count / 2)] }) | Sort-Object
    $m = @($m); $c = $m.Count
    $mid = ($m[[Math]::Floor(($c - 1) / 2)] + $m[[Math]::Floor($c / 2)]) / 2
    $line += '{0,22}' -f $(if ($c -gt 1) { '{0:0} ({1:0}..{2:0})' -f $mid, $m[0], $m[-1] } else { '{0:0}' -f $mid })
  }
  $line
}
'KB per 1000 lines, ms for 10,000'
$more.Keys | Sort-Object | ForEach-Object { $a = @($more[$_] | ForEach-Object { $_[1] } | Sort-Object); '{0,-30}{1,8:0}{2,8:0.00}' -f $_, $more[$_][0][0], $a[[Math]::Floor($a.Count / 2)] }
