. "$PSScriptRoot\lib.ps1"
$log = 'cmd.exe /k "git --no-pager log --oneline -5 & git status -sb & echo."'
Backdrop 'plain'
Open-It $log ''; Shot 's-default'
Check 'the default background' ([M]::At($h, 6, 200)) '0c0c0c'
Save-Settings "theme = iytty-light"
Check 'a light theme at once' ([M]::At($h, 6, 200)) 'f7f7f5'; Shot 's-light'
Save-Settings "theme = nord`nfont-size = 15`ncursor-shape = bar`nline-height = 1.25`nwindow-padding-x = 28`nwindow-padding-top = 22"
Check 'another theme' ([M]::At($h, 6, 200)) '2e3440'; Shot 's-nord'
Save-Settings "theme = nord`nfont-size = huge`ntheme = nrod`ncolour = red"
Check 'a wrong theme' ([M]::At($h, 6, 200)) '0c0c0c'; Shot 's-wrong'
[M]::Press(0x11); Rest 200; [M]::Type($h, 'x'); [M]::Press(0x42); Rest 300; Shot 's-wrong-gone'
[IO.File]::WriteAllText("$data\iytty\themes\mine.txt", "background = #1b2b1b`nforeground = #d0e0c0"); Save-Settings "theme = mine"
Check 'a theme of one''s own' ([M]::At($h, 6, 200)) '1b2b1b'
[IO.File]::WriteAllText("$data\iytty\themes\mine.txt", "background = #2b1b1b"); Rest 700
Check 'which is changed' ([M]::At($h, 6, 200)) '2b1b1b'
Remove-Item "$data\iytty\settings.txt"; Rest 700
Check 'the file is gone' ([M]::At($h, 6, 200)) '0c0c0c'
$k = [IO.File]::Open("$data\iytty\settings.txt", 'Create', 'Write', 'None'); $k.Write([byte[]](35, 35), 0, 2); $k.Flush(); Rest 700; Shot 's-locked'; $k.Close(); Rest 700
Close-It
Backdrop 'picture'
Open-It $log "background-opacity = 0.8"; Shot 's-clear'
$r = New-Object M+R; [M]::GetWindowRect($h, [ref]$r) | Out-Null
"clear: on the screen $([M]::Screen($r.L + 200, $r.B - 60)), $([M]::Screen($r.L + 600, $r.B - 60))"
Save-Settings "background-opacity = 0.6`nbackground-blur = on"; Shot 's-blur'
"blur: on the screen $([M]::Screen($r.L + 200, $r.B - 60)), $([M]::Screen($r.L + 600, $r.B - 60))"
Save-Settings "theme = catppuccin-latte`nbackground-opacity = 0.8`nbackground-blur = on"; Shot 's-blur-light'
Save-Settings "background-opacity = 1"; Shot 's-opaque-again'
Check 'opaque again' ([M]::Screen($r.L + 200, $r.B - 60)) '0c0c0c'
Close-It
# Ctrl and the comma, in a folder that is not there yet.
Backdrop 'plain'
Open-It 'cmd.exe /k prompt $g$g' ''; Remove-Item -Recurse -Force "$data\iytty"; Close-It
$script:data = "$env:TEMP\fresh"; New-Item -ItemType Directory -Force $data | Out-Null
$script:p = [M]::Start("$PWD\iytty_new.exe", 'cmd.exe /k prompt $g$g', $data, 'C:\src\iytty'); Rest 2000; $script:h = [M]::Find($p.Id); [M]::SetForegroundWindow($h) | Out-Null; Rest 300
[M]::Press(0x11, 0xBC); Rest 4000
Check 'the file is made' (Test-Path "$data\iytty\settings.txt") 'True'
Get-Process notepad, Code -ErrorAction SilentlyContinue | ForEach-Object { "an editor: $($_.Name) $($_.MainWindowTitle)" }
[M]::Shot("$out\s-editor.png", 0, 0, 1920, 1080)
Save-Settings "background = #223344"
Check 'a folder made later is watched' ([M]::At($h, 6, 200)) '223344'
Close-It
"$bad failed"; exit $bad
