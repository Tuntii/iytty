. "$PSScriptRoot\lib.ps1"
$all = @()
foreach ($i in 1..25) { [M]::Exit("$PWD\iytty_new.exe", "$env:TEMP\none") | Out-Null; if ($i -gt 5) { $n = 0; $was = 0; $all += ,@(Get-Content marks.txt | ForEach-Object { $a, $b = $_ -split "`t"; [pscustomobject]@{ K = "{0:00} {1}" -f $n++, $a; At = [double]$b / 1000; Took = ([double]$b - $was) / 1000 }; $was = [double]$b }) } }
$all | ForEach-Object { $_ } | Group-Object K | Sort-Object Name | ForEach-Object { $g = $_; $m = { param($f) $v = $g.Group | ForEach-Object $f | Sort-Object; $v[[int][Math]::Floor($v.Count / 2)] }; "typed {0,-20} at {1,7:0.00} ms, took {2,6:0.00} ({3})" -f $g.Name, (& $m { $_.At }), (& $m { $_.Took }), $g.Count }
