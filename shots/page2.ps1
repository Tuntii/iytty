. "$PSScriptRoot\lib.ps1"
# How long a change takes, that the file is whole at any time, and what the screen costs.
function Post([int]$k) { [M]::PostMessageW($h, 0x100, [IntPtr]$k, [IntPtr]1) | Out-Null; [M]::PostMessageW($h, 0x101, [IntPtr]$k, [IntPtr]0xC0000001L) | Out-Null }
function Mem([string]$what) { Rest 1500; $p.Refresh(); "{0,-28} {1:0.0} MB private, {2:0.0} MB in RAM, {3} handles" -f $what, ($p.PrivateMemorySize64 / 1MB), ($p.WorkingSet64 / 1MB), $p.HandleCount }
$f = { [IO.File]::ReadAllText("$data\iytty\settings.txt") }
Open-It 'cmd.exe' "# first`r`nfont-size = 12`r`nhistory = 10000`r`n# last"
Mem 'before'
[M]::Press(0x11, 0xBC); Rest 700; Mem 'the screen is open'
foreach ($i in 1..7) { Post 0x22; Rest 60 }; Post 0x27; Post 0x28; Post 0x28; Rest 300
# Lines kept: 1000 more each time.
$took = @(); $n = 10000
foreach ($i in 1..60) { $s = [Diagnostics.Stopwatch]::StartNew(); $n += 1000; Post 0x27; while ($s.ElapsedMilliseconds -lt 2000) { try { if ((& $f).Contains("history = $n`r")) { break } } catch {} }; $took += $s.Elapsed.TotalMilliseconds; Start-Sleep -Milliseconds 15 }
$a = $took | Sort-Object; "from a key to the file: middle $([Math]::Round($a[30], 1)) ms, 95% under $([Math]::Round($a[57], 1)), longest $([Math]::Round($a[59], 1))"
Check 'each is in the file' ((& $f) -replace "`r`n", '|') "# first|font-size = 12|history = $n|# last"
# Read as often as possible while it is written.
$reads = 0; $broken = 0; $busy = 0; $way = 0x25
foreach ($i in 1..150) { Post $way; if ($i % 40 -eq 0) { $way = 0x4C - $way }; foreach ($j in 1..20) { try { $t = & $f; $reads++; if (-not ($t.StartsWith("# first`r`nfont-size = 12`r`nhistory = ") -and $t.EndsWith("`r`n# last"))) { $broken++; "broken: $t" } } catch { $busy++ } } }
Rest 3000
"$reads times read, $busy times it was just being replaced"; Check 'never half of it' $broken 0
Check 'nothing left beside it' (@(Get-ChildItem "$data\iytty" -File).Name -join ' ') 'settings.txt'
Mem 'after 210 changes'
# All pages, there and back.
foreach ($r in 1..10) { Post 0x24; foreach ($i in 1..8) { Post 0x22 }; Rest 150 }; Mem 'after 90 pages'
Post 0x1B; Post 0x1B; Mem 'closed'
foreach ($r in 1..30) { [M]::Press(0x11, 0xBC); Rest 60; Post 0x1B; Rest 40; if ($r % 10 -eq 0) { Mem "opened and closed $r times" } }
Close-It
# Another window follows the same file while it is changed as fast as can be.
Open-It 'cmd.exe' "theme = iytty"; $one = $h; $q = [M]::Start("$PWD\iytty_new.exe", 'cmd.exe', $data, 'C:\src\iytty'); Rest 1500; $two = [M]::Find($q.Id)
[M]::SetWindowPos($two, [IntPtr]::Zero, 1240, 90, 640, 500, 0x4) | Out-Null; [M]::SetForegroundWindow($one) | Out-Null; Rest 300; [M]::Press(0x11, 0xBC); Rest 500; Post 0x27; $wrong = 0
foreach ($r in 1..6) { foreach ($i in 1..12) { Post 0x27; Start-Sleep -Milliseconds 25 }; foreach ($i in 1..12) { Post 0x25; Start-Sleep -Milliseconds 25 } }; foreach ($i in 1..7) { Post 0x27 }; Rest 1200
"the file says $((& $f).Trim())"; $c = New-Object M+R; [M]::GetClientRect($two, [ref]$c) | Out-Null
Check 'the other window has the same colours' ([M]::At($two, 400, ($c.B - 60))) ([M]::At($one, 700, 600)); Check 'and no word of trouble' ([M]::At($two, 400, ($c.B - 12))) ([M]::At($two, 400, ($c.B - 60))); [M]::Shot("$out\q-two.png", 80, 50, 1840, 700)
Stop-Process -Id $q.Id -Force; Close-It
# It ends in the middle of many changes.
$gone = 0; $n = @()
foreach ($r in 1..14) { Open-It 'cmd.exe' "# first`r`nhistory = 10000`r`n# last"; [M]::Press(0x11, 0xBC); Rest 300; foreach ($i in 1..7) { Post 0x22 }; Post 0x27; Post 0x28; Post 0x28; foreach ($i in 1..120) { Post 0x27 }; Start-Sleep -Milliseconds (150 + 53 * $r); Stop-Process -Id $p.Id -Force; $p.WaitForExit()
  $t = if (Test-Path "$data\iytty\settings.txt") { & $f } else { '' }; if ($t.StartsWith("# first`r`nhistory = ") -and $t.EndsWith("`r`n# last")) { $n += ($t -split "`r`n")[1] } else { $gone++; "bad: '$t'" } }
"ended at: $($n -join ', ')"; Check 'the file is whole each time' $gone 0
"$bad failed"; exit $bad
