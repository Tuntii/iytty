. "$PSScriptRoot\lib.ps1"
function Say-It([string]$s) { [M]::Type($h, $s); [M]::Press(0x0D); Rest 400 }
function New-Tab { [M]::Press(0x11, 0x10, 0x54); Rest 1800 }
function Name { ([M]::Title($h)) -replace '^Administrator: +', '' }
function At([int]$x, [int]$y, [uint32]$f = 0) { $r = New-Object M+R; [M]::GetWindowRect($h, [ref]$r) | Out-Null; [M]::Mouse($r.L + $x, $r.T + $y, $f); Rest 60 }
Backdrop 'plain'
Open-It 'cmd.exe' ''
Say-It 'title one'; New-Tab; Say-It '$host.UI.RawUI.WindowTitle="two"'; New-Tab; Say-It '$host.UI.RawUI.WindowTitle="three"'; New-Tab; Say-It '$host.UI.RawUI.WindowTitle="four"'; Rest 900
Shot 'before'; Check 'the last one is in front' (Name) 'four'
# The one on the left, held and moved to the right in steps.
At 100 20 2; foreach ($x in 102, 103) { At $x 20 }; Shot 'held'; Check 'a press shows it' (Name) 'one'
foreach ($x in 120, 180, 240, 300, 340) { At $x 20 }; Shot 'half'
foreach ($x in 400, 460, 520, 560) { At $x 20 }; Shot 'further'; At 560 20 4; Rest 200; Shot 'let-go'
Check 'it is still in front' (Name) 'one'
# Which are where: the left Ctrl and Alt with a number.
$names = foreach ($i in 1..4) { [M]::Press(0x11, 0x12, 0x30 + $i); Rest 300; Name }; Check 'their order' ($names -join ' ') 'two three one four'
# Far outside: the end. Then a click with a shaking hand moves none.
At 100 20 2; foreach ($x in 300, 700, 1100, 1300) { At $x -30 }; At 1300 -30 4; Rest 200
$names = foreach ($i in 1..4) { [M]::Press(0x11, 0x12, 0x30 + $i); Rest 300; Name }; Check 'to the end' ($names -join ' ') 'three one four two'
At 100 20 2; At 103 21; At 100 20 4; Check 'a click' (Name) 'three'
$names = foreach ($i in 1..4) { [M]::Press(0x11, 0x12, 0x30 + $i); Rest 300; Name }; Check 'moves none' ($names -join ' ') 'three one four two'
# The settings are a tab too, but always the last one.
[M]::Press(0x11, 0xBC); Rest 600; Check 'the settings' (Name) 'settings'
At 830 20 2; foreach ($x in 700, 500, 300) { At $x 20 }; Shot 'settings-held'; At 300 20 4; Rest 200; [M]::Press(0x11, 0x12, 0x39); Rest 300; Check 'they do not move' (Name) 'settings'
At 100 20 2; foreach ($x in 300, 700, 1100, 1300) { At $x 20 }; Shot 'beside-settings'; At 1300 20 4; Rest 200; Check 'the first one goes far' (Name) 'three'
$names = foreach ($i in 1..5) { [M]::Press(0x11, 0x12, 0x30 + $i); Rest 300; Name }; Check 'but not past them' ($names -join ' ') 'one four two three settings'
[M]::Press(0x1B); Rest 400; Check 'closed' (Name) 'three'
Say-It 'exit'; Rest 900; Check 'its shell is its own, and the one to its left comes' (Name) 'two'
Close-It
"$bad failed"; exit $bad
