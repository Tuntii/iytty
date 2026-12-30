# Each by turns: before (main) and after, a program's calls through the console without the window.
$ErrorActionPreference = 'Continue'
iyi build --release bench/console.iyi -o after.exe; iyi run --release bench/core.iyi | Tee-Object after.txt | Out-Null
git checkout -q origin/main -- iytty; iyi build --release bench/console.iyi -o before.exe
if (-not (Test-Path after.exe) -or -not (Test-Path before.exe)) { throw 'no build' }
"CORE"; Get-Content after.txt | Select-Object -First 14
$short = "$PWD\short.txt"; [IO.File]::WriteAllLines($short, (1..100000 | ForEach-Object { "line $_" }))
$turk = "$PWD\turk.txt"; [IO.File]::WriteAllText($turk, ((1..60000 | ForEach-Object { "$([char]0xE7)$([char]0xF6)$([char]0xFC) line $_" }) -join "`r`n"), [Text.Encoding]::GetEncoding(28591))
'@for /L %%i in (1,1,3000) do @color' | Out-File -Encoding ascii none.cmd
"@chcp 1252 >nul`r`n@type `"$turk`"" | Out-File -Encoding ascii turk.cmd
$got = @{}
foreach ($i in 0..10) { foreach ($n in $(if ($i % 2) { 'before', 'after' } else { 'after', 'before' })) { foreach ($t in @{ k = 'short lines'; c = @('cmd', '/c', 'type', $short) }, @{ k = 'code page 1252'; c = @('cmd', '/c', "$PWD\turk.cmd") }) {
  $o = & "./$n.exe" @($t.c); $m = [regex]::Match("$o", '([\d.]+) s, iytty at work for (\d+) ms.* (\d+) lines'); $key = "$($t.k) | $n"
  if (-not $m.Success) { "NOT READ $key $o"; continue }; if (-not $got[$key]) { $got[$key] = @() }; $got[$key] += , @([double]$m.Groups[2].Value, [double]$m.Groups[1].Value, [int]$m.Groups[3].Value) } } }
foreach ($k in $got.Keys | Sort-Object) { $w = $got[$k] | ForEach-Object { $_[0] } | Sort-Object; $s = $got[$k] | ForEach-Object { $_[1] } | Sort-Object; "MID $k | at work $($w[[int][math]::Floor($w.Count/2)]) ms ($($w[0])-$($w[-1])) | $($s[[int][math]::Floor($s.Count/2)]) s | $($got[$k][0][2]) lines" }
exit 0
