. "$PSScriptRoot\lib.ps1"
# Keys: Ctrl 11, Shift 10, Enter 0D, Esc 1B, V 56.
function Say-It([string]$s) { [M]::Type($h, $s); [M]::Press(0x0D); Rest 700 }
function Paste([string]$s) { [Windows.Forms.Clipboard]::SetText($s); [M]::Press(0x11, 0x10, 0x56); Rest 700 }
function Made { @(Get-ChildItem C:\made -ErrorAction SilentlyContinue).Count }
Backdrop 'plain'; New-Item -ItemType Directory -Force C:\made | Out-Null
$three = "echo one >C:\made\1`r`necho two >C:\made\2`r`necho three >C:\made\3`r`n"
Open-It 'cmd.exe'
Paste "echo x >C:\made\0`r`n"; Rest 500; Check 'one line goes in as before' (Made) 1
Paste $three; Shot 'v-ask'; Check 'three wait' (Made) 1
[M]::Press(0x1B); Rest 700; Check 'Esc: none' (Made) 1
Paste $three; [M]::Press(0x0D); Rest 1200; Check 'Enter: all of them' (Made) 4; Shot 'v-pasted'
Paste ((1..40 | ForEach-Object { "echo $_ and a rather long line that goes on and on, ğüşıöç, until there is no more room for it in the box" }) -join "`n"); Shot 'v-many'; [M]::Press(0x1B); Close-It
Open-It 'cmd.exe' "confirm-paste = off`ntheme = iytty-light"; Remove-Item C:\made\*; Paste $three; Rest 700; Check 'off: at once' (Made) 3; Close-It
# A program that asked to be told: bash.
$env:Path = "C:\Program Files\Git\usr\bin;$env:Path"
Open-It '"C:\Program Files\Git\bin\bash.exe" -i -l'; Rest 2500; Paste "echo a`necho b`n"; Rest 500; Shot 'v-bash'; Close-It
"$bad failed"; exit $bad
