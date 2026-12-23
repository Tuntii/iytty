. "$PSScriptRoot\lib.ps1"
function Say-It([string]$s) { [M]::Type($h, $s); [M]::Press(0x0D); Rest 400 }
function New-Tab { [M]::Press(0x11, 0x10, 0x54); Rest 1800 }
Backdrop 'picture'
$log = 'cmd.exe /k "git --no-pager log --oneline -5 & git status -sb & echo."'
Open-It $log "background-opacity = 0.8`nbackground-blur = on"; Shot 'l-blur'
Save-Settings "background-opacity = 0.75"; Shot 'l-clear'
Backdrop 'plain'; [M]::SetForegroundWindow($h) | Out-Null; Rest 300
Save-Settings "theme = iytty-light"; New-Tab; Shot 'l-light'
Save-Settings "theme = nord`ntab-position = bottom`ntitle-height = 34`ntab-radius = 4`nwindow-radius = 0"; Shot 'l-bottom'
Save-Settings "theme = gruvbox-dark`nheart = off`nwindow-radius = 24`nwindow-border-color = #fabd2f`ntitle-background = #1d2021"; Shot 'l-round'
Save-Settings "title-bar = auto"; Shot 'l-tabs'; [M]::Press(0x11, 0x10, 0x57); Rest 1500; Shot 'l-no-bar'
Save-Settings "heart-idle = o_o`nheart-color = #f5c2e7`ntheme = catppuccin-mocha"; Shot 'l-heart'
Close-It
# More tabs than there is room for.
Open-It 'cmd.exe /k prompt $g$s' ''; foreach ($i in 1..11) { [M]::Press(0x11, 0x10, 0x54); Rest 700 }; Rest 1500; Shot 'l-many'
"memory with 12: $([Math]::Round((Get-Process -Id $p.Id).PrivateMemorySize64 / 1MB, 1)) MB, handles $((Get-Process -Id $p.Id).HandleCount)"
Close-It
"$([M]::Scale(150))"; Rest 2500
Open-It $log ''; "dpi $([M]::GetDpiForWindow($h))"; New-Tab; Shot 'l-150'
Close-It
"$([M]::Scale(100))"
"$bad failed"; exit $bad
