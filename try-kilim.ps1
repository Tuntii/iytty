$ErrorActionPreference = 'Continue'
New-Item -ItemType Directory out | Out-Null
function Build($name) { iyi build --release iytty.iyi -o "out/$name.exe" 2>&1 | Select-Object -Last 25 | Out-Host; if (-not (Test-Path "out/$name.exe")) { "BUILD FAILED $name" } }
Build now
Build again
$w = 'iytty/win/window.iyi'; $was = Get-Content $w -Raw
$is = $was.Replace('__std_type_info_destroy_list libvcruntime.lib")]', '__std_type_info_destroy_list libvcruntime.lib /OPT:REF")]'); if ($is -eq $was) { throw 'no such line' }
Set-Content $w $is -NoNewline; Build ref; Set-Content $w $was -NoNewline
iyi get github.com/tuntii/kilim@v0.34.0 2>&1 | Out-Host
git diff iyi.mod | Out-Host
'--- v0.34.0 with nothing changed'; Build k34_plain
$f = 'iytty/win/font.iyi'; $t = Get-Content $f -Raw
$t2 = $t.Replace('com(Proc(Void*, UInt64, Void*, Void*, UInt32, Nil), slot(@target, 28))', 'com(Proc(Void*, LibD2D::PointF, Void*, Void*, UInt32, Nil), slot(@target, 28))'); if ($t2 -eq $t) { throw 'no such line' }
Set-Content $f $t2 -NoNewline
'--- v0.34.0 with point'; Build k34
$vs = & "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe" -latest -products * -property installationPath
$dump = Get-Item "$vs\VC\Tools\MSVC\*\bin\Hostx64\x64\dumpbin.exe" | Select-Object -Last 1
foreach ($e in Get-ChildItem out/*.exe) {
  $s = & $dump /nologo /headers $e.FullName | Out-String
  $text = [regex]::Match($s, '\.text name\s+(\w+) virtual size').Groups[1].Value; $r = [regex]::Match($s, '\.rdata name\s+(\w+) virtual size').Groups[1].Value
  "SIZE $($e.BaseName) $($e.Length) text $([Convert]::ToInt32($text,16)) rdata $([Convert]::ToInt32($r,16)) imports $((& $dump /nologo /imports $e.FullName | Select-String '^\s+[0-9A-F]+\s+\w+$').Count)"
}
# Times, by turns, so that the machine's moods meet all of them.
$env:APPDATA = "$PWD\appdata"; New-Item -ItemType Directory "$env:APPDATA\iytty" -Force | Out-Null; 'updates = off' | Out-File -Encoding ascii "$env:APPDATA\iytty\settings.txt"
$big = "$PWD\big.txt"; [IO.File]::WriteAllLines($big, (1..50000 | ForEach-Object { "$_ the quick brown fox jumps over the lazy dog 0123456789" }))
$names = @('now', 'again', 'ref', 'k34' | Where-Object { Test-Path "out/$_.exe" }); $open = @{}; $print = @{}; $mem = @{}; $ram = @{}
$names | ForEach-Object { $open[$_] = @(); $print[$_] = @(); $mem[$_] = @(); $ram[$_] = @() }
function Took($exe, $what) { $c = [Diagnostics.Stopwatch]::StartNew(); $p = Start-Process "out\$exe.exe" -ArgumentList $what -PassThru; $null = $p.Handle; if (-not $p.WaitForExit(60000)) { $p.Kill(); return -1 }; $c.Elapsed.TotalMilliseconds }
$names | ForEach-Object { $null = Took $_ 'cmd.exe /c exit' }
foreach ($i in 0..59) { foreach ($k in 0..($names.Count - 1)) { $n = $names[($i + $k) % $names.Count]; $open[$n] += Took $n 'cmd.exe /c exit' } }
foreach ($i in 0..14) { foreach ($k in 0..($names.Count - 1)) { $n = $names[($i + $k) % $names.Count]; $print[$n] += Took $n "cmd.exe /c type $big" } }
foreach ($i in 0..5) { foreach ($k in 0..($names.Count - 1)) { $n = $names[($i + $k) % $names.Count]
  $p = Start-Process "out\$n.exe" -ArgumentList 'cmd.exe' -PassThru; Start-Sleep 4; $p.Refresh(); $mem[$n] += $p.PrivateMemorySize64 / 1MB; $ram[$n] += $p.WorkingSet64 / 1MB; $p.Kill(); $p.WaitForExit() } }
function Mid($a) { $s = @($a | Sort-Object); '{0:n2} ({1:n2}-{2:n2})' -f $s[[int][math]::Floor($s.Count / 2)], $s[[int][math]::Floor($s.Count / 4)], $s[[int][math]::Floor($s.Count * 3 / 4)] }
foreach ($n in $names) { "TIME $n open ms $(Mid $open[$n]) | 50,000 lines ms $(Mid $print[$n]) | own MB $(Mid $mem[$n]) | RAM MB $(Mid $ram[$n])" }
exit 0
