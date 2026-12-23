. "$PSScriptRoot\lib.ps1"
# Keys: Ctrl 11, Shift 10, Alt 12, Enter 0D.
function Say-It([string]$s) { [M]::Type($h, $s); [M]::Press(0x0D); Rest 500 }
function Kids { @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($p.Id)").Count }
function Kid { (Get-CimInstance Win32_Process -Filter "ParentProcessId=$($p.Id)" | Sort-Object CreationDate | Select-Object -Last 1).CommandLine }
function Ask([string]$s) { Remove-Item C:\n.txt -ErrorAction SilentlyContinue; Say-It "$s >C:\n.txt"; Rest 300; if (Test-Path C:\n.txt) { "$(Get-Content C:\n.txt -Raw)".Trim() } }
Backdrop 'plain'

# A shell and a folder of one's own, without a command. Open-It wants one, so a space.
Open-It ' ' "shell = cmd.exe /k prompt mine`$g`nstart-folder = C:\Windows`nkey-new-tab = ctrl+t, f2`nkey-close-pane = none`nkey-split = ctrl+shift+c`nkey-font-larger = alt+x`nhistory = 50"
Check 'the shell' (Kid) 'cmd.exe /k prompt mine$g'; Check 'its folder' (Ask 'cd') 'C:\Windows'
[M]::Press(0x11, 0x10, 0x54); Rest 1500; Check 'not the old keys' (Kids) 1
[M]::Press(0x11, 0x54); Rest 1500; Check 'Ctrl+T' (Kids) 2; Check 'the same shell' (Kid) 'cmd.exe /k prompt mine$g'
[M]::Press(0x71); Rest 1500; Check 'F2' (Kids) 3
[M]::Press(0x11, 0x10, 0x57); Rest 1200; Check 'none closes' (Kids) 3
[M]::Press(0x11, 0x10, 0x43); Rest 1500; Check 'a pane, by the keys that copied' (Kids) 4
[M]::Press(0x12, 0x58); Rest 500; [M]::Press(0x12, 0x58); Rest 500; Say-It 'echo larger'; Shot 'q-keys'
# Changed while it runs.
Save-Settings "shell = cmd.exe /k prompt mine`$g`nkey-close-pane = ctrl+q`nkey-copy = ctrl+q`nkey-paste = ctrl+`nstart-folder = C:\nowhere`nbell = loud"; Shot 'q-wrong'
[M]::Press(0x11, 0x51); Rest 1500; Check 'of two with the same keys the upper one' (Kids) 4
Save-Settings "shell = cmd.exe /k prompt mine`$g`nkey-close-pane = ctrl+q"; [M]::Press(0x11, 0x51); Rest 1500; Check 'changed at once' (Kids) 3
Close-It
# A shell that is not there.
Open-It ' ' 'shell = nosuch.exe -x'; Rest 1500; Check 'PowerShell instead' ((Kid) -like 'powershell.exe*') 'True'; Shot 'q-shell'; Close-It
# Nothing set: PowerShell, and the history. The bell flashes only when iytty is behind.
Open-It 'cmd.exe' "history = 20`nbell = flash, sound"; Say-It 'for /l %i in (1,1,3000) do @echo %i --------------------------------------------------------------------------------'; Rest 5000
foreach ($i in 1..110) { [M]::Press(0x10, 0x21) }; Rest 300; Shot 'q-history'
Say-It "echo $([char]7)"; Rest 500; Check 'it goes on after a ring' ((Ask 'echo %N%x') -like '*x') 'True'; Close-It
"$bad failed"; exit $bad
