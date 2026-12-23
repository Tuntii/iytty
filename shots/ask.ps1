. "$PSScriptRoot\lib.ps1"
# Keys: Ctrl 11, Shift 10, Alt 12, Enter 0D, Esc 1B, Tab 09.
function Say-It([string]$s) { [M]::Type($h, $s); [M]::Press(0x0D); Rest 700 }
function Kids { @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($p.Id)").Count }
function Left([int]$ms = 1500) { Rest $ms; $p.Refresh(); $p.HasExited }
function Bounds { $r = New-Object M+R; [M]::GetWindowRect($h, [ref]$r) | Out-Null; $r }
$X = [IntPtr]::Zero
Backdrop 'plain'
# Nothing runs: closed at once, by each way.
Open-It 'cmd.exe'; [M]::PostMessageW($h, 0x10, $X, $X) | Out-Null; Check 'an idle window closes' (Left) 'True'; Close-It
Open-It 'cmd.exe'; [M]::Press(0x11, 0x10, 0x54); Rest 2500; Check 'two' (Kids) 2; [M]::Press(0x11, 0x10, 0x57); Rest 1500; Check 'an idle tab closes' (Kids) 1
# A program runs.
Say-It 'ping -n 300 127.0.0.1'; $r = Bounds
[M]::Click($r.Ri - 24, $r.T + 22); Check 'the window asks' (Left) 'False'; Shot 'a-window'
[M]::Press(0x1B); Rest 500; Shot 'a-gone'; Check 'Esc: it stays' (Left 300) 'False'
[M]::PostMessageW($h, 0x10, $X, $X) | Out-Null; Rest 400; [M]::Press(0x09); Rest 200; Shot 'a-cancel'; [M]::Press(0x0D); Check 'Enter on Cancel: it stays' (Left) 'False'
[M]::PostMessageW($h, 0x10, $X, $X) | Out-Null; Rest 400; [M]::Click($r.L + 60, $r.B - 60); Check 'a press next to it: it stays' (Left) 'False'
[M]::Type($h, 'x'); [M]::ShowWindow($h, 6) | Out-Null; Rest 500; [M]::PostMessageW($h, 0x10, $X, $X) | Out-Null; Rest 800; Check 'it comes up to ask' ([M]::IsIconic($h)) 'False'
[M]::Press(0x1B); Rest 300
# A second tab with a program, a pane next to it, and one that is idle.
[M]::Press(0x11, 0x10, 0x54); Rest 2500; Say-It 'ping -n 300 127.0.0.1'; [M]::Press(0x12, 0x10, 0x44); Rest 2500; Check 'three' (Kids) 3
[M]::Press(0x11, 0x10, 0x57); Rest 1500; Check 'the idle pane closes' (Kids) 2
[M]::Press(0x12, 0x10, 0x44); Rest 2500; [M]::Press(0x12, 0x25); Rest 300; [M]::Press(0x11, 0x10, 0x57); Rest 500; Shot 'a-pane'
Check 'the pane asks' (Kids) 3; [M]::Press(0x1B); Rest 300
[M]::Press(0x11, 0x12, 0x31); Rest 500; $m = [M]::Title($h)
# The middle button on the tab behind.
[M]::Mouse(($r.L + 340), ($r.T + 22), 0x20); [M]::Mouse(($r.L + 340), ($r.T + 22), 0x40); Rest 600; Shot 'a-tab'; Check 'the tab asks' (Kids) 3
[M]::PostMessageW($h, 0x10, $X, $X) | Out-Null; Rest 500; Shot 'a-both'; [M]::Press(0x1B); Rest 300; [M]::Press(0x11, 0x10, 0x57); Rest 500
# While output runs under it the box stays as it is.
$b = [M]::At($h, 556, 319); Rest 2500; Check 'it stays over what changes' ([M]::At($h, 556, 319)) $b
[M]::Press(0x0D); Rest 1500; Check 'Enter closes the pane' (Kids) 2
[M]::PostMessageW($h, 0x10, $X, $X) | Out-Null; Rest 500; [M]::Press(0x0D); Check 'and the window' (Left 3000) 'True'; Close-It
# In other clothes, and small.
Open-It 'cmd.exe' "theme = iytty-light`ntab-radius = 4"; Say-It 'ping -n 300 127.0.0.1'; [M]::PostMessageW($h, 0x10, $X, $X) | Out-Null; Rest 500; Shot 'a-light'
[M]::SetWindowPos($h, $X, 0, 0, 280, 120, 0x6) | Out-Null; Rest 500; Shot 'a-small'; Close-It
Open-It 'cmd.exe' "theme = nord`nheart = off`nbackground-opacity = 0.8`npane-style = card"; Say-It 'ping -n 300 127.0.0.1'; [M]::PostMessageW($h, 0x10, $X, $X) | Out-Null; Rest 500; Shot 'a-nord'; Close-It
# Not asked for.
Open-It 'cmd.exe' 'confirm-close = off'; Say-It 'ping -n 300 127.0.0.1'; [M]::PostMessageW($h, 0x10, $X, $X) | Out-Null; Check 'off: it closes' (Left 3000) 'True'; Close-It
Open-It 'ping.exe -n 300 127.0.0.1'; [M]::PostMessageW($h, 0x10, $X, $X) | Out-Null; Check 'no shell: it asks' (Left) 'False'; Close-It
"$bad failed"; exit $bad
