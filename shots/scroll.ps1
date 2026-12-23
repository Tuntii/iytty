. "$PSScriptRoot\lib.ps1"
# The scroll bar: seen while the view moves, held by the mouse, gone after a second.
function Wheel([int]$notches, [int]$x = 400, [int]$y = 400) { $d = [Math]::Sign($notches) * 120; foreach ($i in 1..[Math]::Abs($notches)) { [M]::PostMessageW($h, 0x20A, [IntPtr]([int64]($d -band 0xFFFF) -shl 16), [IntPtr]([int64]($y -shl 16) -bor $x)) | Out-Null }; Rest 150 }
# From the window's top: where the bar begins and ends in a column of pixels, or none.
function Bar([int]$x) { $c = New-Object M+R; [M]::GetClientRect($h, [ref]$c) | Out-Null; [M]::Grab($h, $x, 0, 1, $c.B); $from = -1; $to = -1; foreach ($y in 50..($c.B - 8)) { if ([M]::Px($x, $y) -ne [M]::Px($x, 47)) { if ($from -lt 0) { $from = $y }; $to = $y } }; if ($from -lt 0) { 'none' } else { "$from-$to" } }
$fill = 'cmd.exe /k "prompt $g$s & cls & for /L %i in (1,1,300) do @echo line %i of three hundred"'
[M]::SetCursorPos(1800, 1000) | Out-Null
Backdrop 'plain'; Open-It $fill ''; Rest 1500
$c = New-Object M+R; [M]::GetClientRect($h, [ref]$c) | Out-Null; $x = $c.Ri - 9; "client $($c.Ri)x$($c.B)"
Check 'none at first' (Bar $x) 'none'
Wheel 30; $b = Bar $x; "bar $b"; Check 'one while the wheel turns' ($b -ne 'none') $true; Shot 'b-wheel'
Rest 1500; Check 'gone after a second' (Bar $x) 'none'
[M]::Press(0x10, 0x21); $b2 = Bar $x; "after Shift+PageUp $b2"; Check 'higher up' ([int]$b2.Split('-')[0] -lt [int]$b.Split('-')[0]) $true
Wheel 200; $top = Bar $x; "at the top $top"; Check 'at the top' ($top.Split('-')[0] -in '52', '53') $true
# The mouse holds it, and it stays as long as the mouse is there.
$middle = 90 + 60; [M]::Mouse(120 + $x, $middle, 0); Rest 1600; Check 'it stays under the mouse' ((Bar $x) -ne 'none') $true
[M]::Mouse(120 + $x, $middle, 2); [M]::Mouse(120 + $x - 200, $middle + 250, 0); Rest 200; $b = Bar $x; "dragged by 250: $b"; Check 'dragged' ([Math]::Abs([int]$b.Split('-')[0] - [int]$top.Split('-')[0] - 250) -le 1) $true; Shot 'b-drag'
[M]::Mouse(120 + $x, 1000, 0); Rest 200; $b = Bar $x; "to the end: $b"; [M]::Mouse(120 + $x, 1000, 4)
Check 'at the end' ([Math]::Abs([int]$b.Split('-')[1] - (52 + 19 * 30)) -le 2) $true
[M]::Mouse(1800, 1000, 0); Rest 1500; Check 'gone again' (Bar $x) 'none'
# A click beside it brings it there, and does not go to the text.
Wheel 1; [M]::Click(120 + $x, 90 + 200); Rest 200; $b = Bar $x; $m = ([int]$b.Split('-')[0] + [int]$b.Split('-')[1]) / 2; "clicked at 200: $b"; Check 'it comes to a click' ([Math]::Abs($m - 200) -le 2) $true
[M]::Mouse(1800, 1000, 0); [M]::Type($h, 'x'); Rest 1300; Check 'typing goes to the end, without one' (Bar $x) 'none'
Save-Settings "scroll-bar = off"; Wheel 10; Check 'off' (Bar $x) 'none'; Close-It
# Its own looks, panes as cards, and a light theme.
Open-It $fill "scroll-bar-width = 4`nscroll-bar-color = #fabd2f`npane-style = card"; Rest 1000; [M]::Press(0x12, 0x10, 0x44); Rest 2500; Wheel 40 400 400; Shot 'b-cards'; Close-It
Open-It $fill "theme = iytty-light"; Rest 1000; Wheel 60; Shot 'b-light'; Close-It
Backdrop 'picture'; Open-It $fill "background-opacity = 0.8"; Rest 1000; Wheel 60; Shot 'b-clear'; Close-It
"$bad failed"; exit $bad
