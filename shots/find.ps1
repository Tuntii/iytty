. "$PSScriptRoot\lib.ps1"
# Looking for text, with real keys. Where the view is, is told by the selected cells: their colour is looked for in the column of the text.
$sel = '264f78'
function Row([int]$col, [string]$colour) { $c = New-Object M+R; [M]::GetClientRect($h, [ref]$c) | Out-Null; $x = 16 + 9 * $col + 1; [M]::Grab($h, $x, 0, 1, $c.B); $all = @(); foreach ($r in 0..29) { if ([M]::Px($x, 52 + 19 * $r + 1).ToString('x6') -eq $colour) { $all += $r } }; if ($all) { $all -join ',' } else { 'none' } }
function Say([string]$keys) { foreach ($c in $keys.ToCharArray()) { [M]::PostMessageW($h, 0x102, [IntPtr][int]$c, [IntPtr]1) | Out-Null; Rest 15 }; Rest 150 }
function Open-Box { [M]::Press(0x11, 0x10, 0x46); Rest 200 }
$text = (1..9999 | ForEach-Object { if ($_ % 1000 -eq 0) { "line $_ IŞIK söndü" } else { "line $_" } }) -join "`r`n"
New-Item -ItemType Directory -Force C:\src\iytty | Out-Null; [IO.File]::WriteAllText('C:\src\iytty\many.txt', $text + "`r`n", (New-Object Text.UTF8Encoding $false))
$cmd = 'cmd.exe /k "prompt $g$s & chcp 65001 > nul"'
function Fill { [M]::Type($h, 'cls & type many.txt'); [M]::Press(0x0D); Rest 2000 }
$colours = "selection-background = #$sel`nfind-background = #5a4a10"
Backdrop 'plain'; Open-It $cmd $colours; Fill
Open-Box; Shot 'f-empty'
Say 'line 9999'; Check 'the last line' (Row 0 $sel) '27'; Shot 'f-first'
foreach ($i in 1..12) { [M]::Press(0x08) }; Say ([string][char]0x130 + [char]0x15F + [char]0x131 + 'k'); Check 'I with a dot is not I' (Row 10 $sel) 'none'; Shot 'f-none'
foreach ($i in 1..4) { [M]::Press(0x08) }; Say ([string][char]0x131 + [char]0x15F + [char]0x131 + 'k'); Check 'far back, in the middle' (Row 10 $sel) '15'; Shot 'f-back'
[M]::Press(0x0D); Rest 200; Check 'further back' (Row 10 $sel) '15'; [M]::Press(0x26); Rest 200; Check 'and once more' (Row 10 $sel) '15'; Shot 'f-further'
[M]::Press(0x10, 0x0D); Rest 200; [M]::Press(0x28); Rest 200; Check 'on again' (Row 10 $sel) '15'; Shot 'f-on'
[M]::Press(0x1B); Rest 200; Check 'it stays selected' (Row 10 $sel) '15'; Shot 'f-closed'
[M]::Type($h, 'x'); Rest 200; Check 'typing goes to the end' (Row 10 $sel) 'none'; [M]::Press(0x08)
# Many on one screen; the buttons of the box.
Open-Box; Shot 'f-again'; Say 'LINE 99'; Shot 'f-many'; Check 'the others are marked' ((Row 0 '5a4a10').Split(',').Count -gt 20) $true
$c = New-Object M+R; [M]::GetClientRect($h, [ref]$c) | Out-Null; $bx = 120 + $c.Ri - 20 - 6 - 13; $by = 90 + 46 + 8 + 18
$was = Row 0 $sel; [M]::Click($bx - 52, $by); Rest 200; $now = Row 0 $sel; "$was, then $now"; Check 'the arrow goes back one' ([int]$was - [int]$now) 1
[M]::Click($bx - 26, $by); Rest 200; Check 'the other one on again' (Row 0 $sel) $was; Shot 'f-hot'
[M]::Click($bx, $by); Rest 200; Check 'the cross closes it' (Row 0 '5a4a10') 'none'
# The program gets nothing of it: its line is still empty.
[M]::Type($h, "echo here`r"); Rest 400; Shot 'f-after'; $p.Refresh(); "$([Math]::Round($p.PrivateMemorySize64 / 1MB, 1)) MB after 10,000 lines and looking for them"
Close-It
Open-It $cmd "theme = iytty-light"; Fill; Open-Box; Say 'line 98'; Shot 'f-light'; Close-It
Open-It $cmd "pane-style = card"; Fill; [M]::Press(0x12, 0x10, 0x44); Rest 2500; [M]::Press(0x12, 0x25); Rest 300; Open-Box; Say 'line 7000'; Shot 'f-cards'; Close-It
# Windows' own console: does `type` in the same line know what chcp said?
[IO.File]::WriteAllText('C:\src\iytty\few.txt', "one IŞIK söndü`r`n", (New-Object Text.UTF8Encoding $false)); $one = '/k "prompt $g$s & chcp 65001 > nul & cls & type C:\src\iytty\few.txt"'
$q = Start-Process conhost.exe -ArgumentList "cmd.exe $one" -PassThru; Rest 2500; [M]::Shot("$out\f-conhost.png", 0, 0, 1300, 700); Stop-Process -Id $q.Id -Force -ErrorAction SilentlyContinue
Open-It "cmd.exe $one" ''; Shot 'f-same-line'; Close-It
"$bad failed"; exit $bad
