. "$PSScriptRoot\lib.ps1"
# Keys: Ctrl 11, Shift 10, Alt 12, Tab 09, Enter 0D.
function Say-It([string]$s) { [M]::Type($h, $s); [M]::Press(0x0D); Rest 400 }
function New-Tab { [M]::Press(0x11, 0x10, 0x54); Rest 1800 }
function Tab([int]$n) { [M]::Press(0x11, 0x12, 0x30 + $n); Rest 250 }
function Kids { @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($p.Id)").Count }
function Bounds { $r = New-Object M+R; [M]::GetWindowRect($h, [ref]$r) | Out-Null; "$($r.L),$($r.T) $($r.Ri - $r.L)x$($r.B - $r.T)" }
function Hit([int]$x, [int]$y) { $r = New-Object M+R; [M]::GetWindowRect($h, [ref]$r) | Out-Null; $l = (($r.T + $y) -shl 16) -bor ($r.L + $x); [M]::SendMessageW($h, 0x84, [IntPtr]::Zero, [IntPtr]$l).ToInt64() }
# A point of the window, and a click there.
function Click-At([int]$x, [int]$y) { $r = New-Object M+R; [M]::GetWindowRect($h, [ref]$r) | Out-Null; [M]::Click($r.L + $x, $r.T + $y); Rest 400 }
if (-not (Test-Path C:\src\kilim)) { New-Item -ItemType Directory C:\src\kilim | Out-Null }
$env:Path = "C:\Program Files\Git\cmd;C:\Program Files\Git\usr\bin;$env:Path"
@'
syntax on
set bg=dark t_Co=16 nu ls=0 nowrap so=0 title titlestring=clusters.iyi\ (iytty)\ -\ VIM
let &t_ts = "\e]0;"
let &t_fs = "\x07"
hi Comment ctermfg=6
hi LineNr ctermfg=3
norm 5Gzt
'@ | Set-Content C:\v.vim
Backdrop 'plain'

# a-1: one tab.
Open-It 'cmd.exe' ''
Say-It 'cls'; Say-It 'git --no-pager log --oneline -5'; Say-It 'git status -sb'; Rest 900; Shot 't-one'
Check 'the size' (Bounds) '120,90 1112x638'
$r = New-Object M+R; [M]::GetClientRect($h, [ref]$r) | Out-Null; Check 'all of it is ours' "$($r.Ri)x$($r.B)" '1112x638'
Check 'text' (Hit 300 300) 1; Check 'the bar' (Hit 500 20) 2; Check 'maximize' (Hit 1054 22) 9; Check 'close' (Hit 1088 22) 1
Check 'left' (Hit 1 300) 10; Check 'right' (Hit 1110 300) 11; Check 'top' (Hit 500 1) 12; Check 'bottom right' (Hit 1108 634) 17; Check 'top left' (Hit 2 8) 13

# imza: the heart's faces.
Say-It 'ping -n 4 127.0.0.1 >nul'; Rest 700; Shot 't-busy'; Rest 3000
Say-It 'git nosuch'; foreach ($i in 1..100) { if ([M]::Title($h) -notlike '*nosuch*') { break }; Rest 100 }; Rest 500; Shot 't-failed'; Check 'the command has ended' ([M]::Title($h) -notlike '*nosuch*') 'True'
Say-It 'git --version'; Rest 700; Shot 't-well'

# a-2: four tabs.
Say-It 'cls'
New-Tab; Say-It 'vim -n -S C:/v.vim iytty/clusters.iyi'; Rest 1500
New-Tab; Say-It 'cd C:\src\kilim; cls; Start-Sleep 5'
New-Tab; Say-It '$Host.UI.RawUI.WindowTitle = "user@server: ~"'
Check 'four programs' (Kids) 4
Tab 2; Rest 5000; Shot 't-four'
Tab 3; Shot 't-third'
Say-It 'Start-Sleep 2; cmd /c exit 3'; Tab 1; Rest 3000; Shot 't-broken'
# The × of the third, then the middle button on the last.
[M]::Press(0x11, 0x09); Rest 300; Shot 't-next'
[M]::Press(0x11, 0x10, 0x09); Rest 300; [M]::Press(0x11, 0x10, 0x09); Rest 300; Shot 't-last'
[M]::Press(0x11, 0x10, 0x57); Rest 1500; Check 'one closed by keys' (Kids) 3
Say-It 'exit'; Rest 1500; Check 'one ended by itself' (Kids) 2; Shot 't-two'
Click-At 150 23; Shot 't-clicked'; Check 'its title' ([M]::Title($h) -like '*cmd*') 'True'
Tab 9; [M]::Press(0x1B); Say-It ':q!'; Rest 700; Say-It 'exit'; Rest 1500; Check 'one is left' (Kids) 1; Shot 't-one-again'
Click-At 139 23; Rest 1800; Check 'the plus' (Kids) 2
[M]::Press(0x11, 0x10, 0x57); Rest 1500; Check 'and one again' (Kids) 1

# The window's buttons.
Click-At 1054 22; Rest 700; Check 'maximized' ([M]::IsZoomed($h)) 'True'; Shot 't-full'
$r = New-Object M+R; [M]::GetClientRect($h, [ref]$r) | Out-Null; "full: $(Bounds), inside $($r.Ri)x$($r.B)"
[M]::ShowWindow($h, 9) | Out-Null; Rest 700; Check 'as it was' (Bounds) '120,90 1112x638'
Click-At 1020 22; Rest 700; Check 'minimized' ([M]::IsIconic($h)) 'True'; [M]::Shot("$out\t-minimized.png", 0, 0, 1400, 800)
[M]::ShowWindow($h, 9) | Out-Null; Rest 700; Check 'back' (Bounds) '120,90 1112x638'; Shot 't-back'
# Dragged by the bar, sized by a corner.
[M]::Mouse(720, 110, 2); foreach ($i in 1..10) { [M]::Mouse(720 + 10 * $i, 110 + 5 * $i, 0) }; [M]::Mouse(820, 160, 4); Rest 500; Check 'dragged' (Bounds) '220,140 1112x638'
[M]::Mouse(1330, 776, 2); foreach ($i in 1..10) { [M]::Mouse(1330 - 30 * $i, 776 - 20 * $i, 0) }; [M]::Mouse(1030, 576, 4); Rest 500; Check 'smaller' (Bounds) '220,140 812x438'; Shot 't-small'
[M]::SetForegroundWindow($h) | Out-Null; [M]::Press(0x5B, 0x25); Rest 1200; "snapped: $(Bounds)"; [M]::Press(0x1B); Rest 500; [M]::Shot("$out\t-snapped.png", 0, 0, 1100, 1080)
[M]::Press(0x5B, 0x27); Rest 900; [M]::Press(0x1B); Rest 300
Click-At 780 22; Rest 1500; "closed: $($p.HasExited)"; Close-It
"$bad failed"; exit $bad
