. "$PSScriptRoot\lib.ps1"
# The settings screen with real keys and the mouse, and what is in the file then.
$file = { [IO.File]::ReadAllText("$data\iytty\settings.txt") }
function Value([string]$key) { $l = @((& $file) -split "`r?`n" | Where-Object { $_ -match "^\s*$key\s*=" }); if ($l) { ($l[-1] -split '=', 2)[1].Trim() } else { 'none' } }
function Keys { foreach ($k in $args) { [M]::Press($k); Rest 40 }; Rest 150 }
function At([int]$x, [int]$y, [uint32]$f = 0) { $r = New-Object M+R; [M]::GetWindowRect($h, [ref]$r) | Out-Null; [M]::Mouse($r.L + $x, $r.T + $y, $f); Rest 60 }
function Click([int]$x, [int]$y) { At $x $y 2; At $x $y 4; Rest 200 }
function Say([string]$s) { foreach ($c in $s.ToCharArray()) { [M]::PostMessageW($h, 0x102, [IntPtr][int]$c, [IntPtr]1) | Out-Null; Rest 15 }; Rest 100 }
function Kids { @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($p.Id)").Count }
function Go([int]$page) { Click 70 (75 + 32 * $page) }
$up = 0x26; $down = 0x28; $left = 0x25; $right = 0x27; $enter = 0x0D
$mine = "# My settings.`r`ntheme = iytty`r`n`r`n# A calmer selection.`r`nselection-background = #5a2a4a`r`nfont-size = 12`r`n"
# A word of the machine's own that would be in the pictures.
Get-Process | Where-Object { $_.MainWindowTitle -eq 'System Properties' } | ForEach-Object { $_.CloseMainWindow() | Out-Null }
Backdrop 'plain'
Open-It 'cmd.exe' $mine
[M]::Type($h, "git --no-pager log --oneline -5`r"); Rest 900
[M]::Press(0x11, 0xBC); Rest 700; Check 'it is a tab' ([M]::Title($h)) 'settings'; Shot 'p-colours'
At 700 300; Keys $right $right $right $right $right $right $right $right $enter; Rest 300
Check 'nord' (Value 'theme') 'nord'; Check 'all else is as it was' (& $file) ($mine.Replace('theme = iytty', 'theme = nord')); Shot 'p-nord'
[M]::Press(0x11, 0x5A); Rest 400; Check 'taken back' (& $file) $mine
Click 460 435; Say '#274b6d'; Shot 'p-typing'; Keys $enter; Check 'typed' (Value 'selection-background') '#274b6d'
Click 460 435; Say 'blue'; Keys $enter; Shot 'p-wrong'; Check 'no colour' (Value 'selection-background') '#274b6d'; Keys 0x1B
Keys 0x2E; Check 'Del: as without the file' (Value 'selection-background') 'none'; Check 'comments stay' ((& $file).Contains('# A calmer selection.')) 'True'
# Held: at once in the window, once in the file.
Backdrop 'picture'; [M]::SetForegroundWindow($h) | Out-Null; Keys 0x23 $up; [M]::Key($left, $false); foreach ($i in 1..9) { Rest 40; [M]::Key($left, $false) }; Rest 100; [M]::Key($left, $true); Rest 400
Check 'half clear' (Value 'background-opacity') '0.5'; Shot 'p-clear'; Keys 0x2E; Check 'and back' (Value 'background-opacity') 'none'
Backdrop 'plain'; [M]::SetForegroundWindow($h) | Out-Null
foreach ($i in 1, 2, 3, 4, 5, 6, 7) { Go $i; if ($i -in 3, 6) { Keys $right }; Shot "p-page-$i" }
# The title bar's height, with the mouse.
Go 4; At 550 119 2; Check 'not yet in the file' (Value 'title-height') 'none'; At 580 119; $r1 = Value 'title-height'; At 520 119; Shot 'p-dragged'; At 520 119 4; Rest 300; "height $(Value 'title-height')"
Check 'only when it is let go' "$r1 $((Value 'title-height') -ne 'none')" 'none True'
[M]::Press(0x11, 0x5A); Rest 400; Check 'one change' (Value 'title-height') 'none'
# Keys.
Go 8; Shot 'p-keys'; Keys $right $down $down $enter; Shot 'p-listening'; [M]::Press(0x11, 0x54); Rest 400; Check 'Ctrl+T' (Value 'key-new-tab') 'ctrl+t'
Keys $down $enter; [M]::Press(0x11, 0x54); Rest 300; Shot 'p-taken'; Check 'is taken' (Value 'key-close-pane') 'none'; Keys 0x1B
$n = Kids; [M]::Press(0x11, 0x54); Rest 2500; Check 'and opens a tab' ((Kids) - $n) 1; Check 'which is in front' ([M]::Title($h) -ne 'settings') 'True'; Shot 'p-tab'
[M]::Press(0x11, 0x09); Rest 400; Check 'the settings are after the tabs' ([M]::Title($h)) 'settings'
# Somebody else writes the file.
Save-Settings ($mine + "heart-color = #30a0f0`r`ntheme = catppuccin-latte`r`n"); Shot 'p-from-outside'
Go 5; Shot 'p-light-heart'; Save-Settings ($mine + "font-size = 200`r`n"); Shot 'p-told'
# Its own key again: the file, in the program for text.
$was = @(Get-Process | ForEach-Object Id); [M]::Press(0x11, 0xBC); Rest 2500; $new = @(Get-Process | Where-Object { $_.Id -notin $was -and $_.MainWindowTitle -like '*settings*' }); "opened by $($new.Name)"; Check 'the file opens' ($new.Count -ge 1) 'True'
$new | Stop-Process -Force; [M]::SetForegroundWindow($h) | Out-Null; Rest 300
[M]::SetWindowPos($h, [IntPtr]::Zero, 120, 90, 640, 400, 0x4) | Out-Null; Rest 400; Go 0; Shot 'p-small'
Go 1; Keys $right $down $enter; Say '9999'; Keys $enter; Shot 'p-small-wrong'; Keys 0x1B
Keys 0x1B 0x1B; Rest 300; Check 'Esc closes it' ([M]::Title($h) -ne 'settings') 'True'; [M]::Type($h, "echo here`r"); Rest 500; Shot 'p-closed'
Close-It
# What was wrong before the screen was opened is said there; its x closes it.
Open-It 'cmd.exe' "font = No Such Font`r`n"; [M]::Press(0x11, 0xBC); Rest 600; Shot 'p-no-font'; Check 'it is there' ([M]::Title($h)) 'settings'
Click 432 23; Check 'the x closes it' ([M]::Title($h) -ne 'settings') 'True'; Close-It
"$bad failed"; exit $bad
