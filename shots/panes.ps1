. "$PSScriptRoot\lib.ps1"
# Keys: Ctrl 11, Shift 10, Alt 12, Enter 0D, arrows 25 left, 26 up, 27 right, 28 down.
function Say-It([string]$s) { [M]::Type($h, $s); [M]::Press(0x0D); Rest 500 }
function Kids { @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($p.Id)").Count }
function Bounds { $r = New-Object M+R; [M]::GetWindowRect($h, [ref]$r) | Out-Null; "$($r.L),$($r.T) $($r.Ri - $r.L)x$($r.B - $r.T)" }
# What a command in the pane that has the keys prints.
function Ask([string]$s) { Remove-Item C:\n.txt -ErrorAction SilentlyContinue; Say-It "$s >C:\n.txt"; Rest 300; if (Test-Path C:\n.txt) { (Get-Content C:\n.txt -Raw).Trim() } }
function Cols { if ((Ask 'mode con') -match 'Columns:\s+(\d+)') { [int]$Matches[1] } }
$env:Path = "C:\Program Files\Git\cmd;C:\Program Files\Git\usr\bin;$env:Path"
@'
function uptime { ' 04:52:10 up 41 days,  2 users,  load average: 0.12' }
function docker { 'web', 'cache', 'db' }
function prompt { 'user@server:~$ ' }
$host.UI.RawUI.WindowTitle = 'user@server: ~'; cls
'@ | Set-Content C:\far.ps1
@'
function iyi { $e = [char]27; foreach ($t in 'command', 'console', 'fuzz', 'history', 'host', 'ink', 'keys') { "$e[32mok$e[m  test/${t}_test.iyi"; Start-Sleep -m 80 }; Start-Sleep 9 }
cls
'@ | Set-Content C:\tests.ps1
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

# a-3 and b-3.
function Three([string]$name, [string]$settings) {
  Open-It 'cmd.exe' $settings; Say-It 'cls'
  [M]::Press(0x11, 0x10, 0x54); Rest 1800
  Say-It 'vim -n -S C:/v.vim iytty/clusters.iyi'; Rest 1500
  [M]::Press(0x12, 0x10, 0xBB); Rest 1800; Say-It '. C:\tests.ps1'
  [M]::Press(0x12, 0x10, 0xBD); Rest 1800; Say-It '. C:\far.ps1'; Say-It 'uptime'; Say-It "docker ps --format '{{.Names}}'"
  [M]::Press(0x12, 0x26); Rest 300; Say-It 'iyi test test'; Rest 1500; Shot $name
  Check "$name, four shells" (Kids) 4
}
Three 'p-line' ''; Close-It
Three 'p-card' "pane-style = card`n"
Save-Settings "pane-style = card`ntheme = iytty-light`ntab-position = bottom`npane-gap = 12`npane-radius = 14`n"; Shot 'p-card-light'
Save-Settings "pane-unfocused-opacity = 0.4`npane-border-color = #f0323c`npane-padding-x = 30`n"; Shot 'p-set'
Close-It

# What the keys and the mouse do.
Open-It 'cmd.exe' ''
$whole = Cols; "alone: $whole columns"
Say-It 'set N=1'
[M]::Press(0x12, 0x10, 0x44); Rest 1800; Check 'two' (Kids) 2; Say-It 'cmd'; Say-It 'set N=2'
Check 'the window stays' (Bounds) '120,90 1112x638'
$half = Cols; Check 'half of it' ($half -gt $whole * 0.4 -and $half -lt $whole / 2) 'True'
[M]::Press(0x12, 0x10, 0x44); Rest 1800; Check 'three' (Kids) 3; Say-It 'cmd'; Say-It 'set N=3'
Check 'above each other, as that is higher than wide' (Cols) $half
[M]::Press(0x12, 0x25); Rest 300; Check 'to the left' (Ask 'echo %N%') 1
[M]::Press(0x12, 0x27); Rest 300; $a = Ask 'echo %N%'; [M]::Press(0x12, 0x28); Rest 300; [M]::Press(0x12, 0x26); Rest 300; Check 'to the right, down and up' "$($a -in 2, 3) $(Ask 'echo %N%')" 'True 2'
[M]::Click(1000, 650); Rest 400; Check 'clicked' (Ask 'echo %N%') 3
Shot 'p-three'
[M]::Press(0x12, 0x10, 0x25); Rest 400; $more = Cols; Check 'wider by keys' ($more -gt $half) 'True'
# The edge between left and right is in the middle, less that step.
$x = 120 + 556 - 24
[M]::Mouse($x, 400, 2); foreach ($i in 1..10) { [M]::Mouse($x + 20 * $i, 400, 0) }; [M]::Mouse($x + 200, 400, 4); Rest 500
$less = Cols; Check 'narrower by the mouse' ($less -lt $half - 10) 'True'; "columns: $whole, $half, $more, $less"; Shot 'p-dragged'
[M]::Press(0x11, 0x10, 0x57); Rest 1500; Check 'one closed' (Kids) 2; Check 'the keys go to its neighbour' (Ask 'echo %N%') 2
Say-It 'exit'; Say-It 'exit'; Rest 1200; Check 'one ended' (Kids) 1; Check 'the room is given back' "$(Cols) $(Ask 'echo %N%')" "$whole 1"
# As many as fit, then a small window, and back.
foreach ($i in 1..12) { [M]::Press(0x12, 0x10, 0x44); Rest 700 }; Rest 1500; "at most: $(Kids)"; Shot 'p-many'
[M]::SetWindowPos($h, [IntPtr]::Zero, 0, 0, 400, 260, 0x6) | Out-Null; Rest 1200; Shot 'p-many-small'
[M]::SetWindowPos($h, [IntPtr]::Zero, 0, 0, 1112, 638, 0x6) | Out-Null; Rest 1200; Shot 'p-many-back'; $p.Refresh(); "$([int]($p.PrivateMemorySize64 / 1MB)) MB private, $($p.HandleCount) handles"
[M]::SetForegroundWindow($h) | Out-Null; $n = Kids; foreach ($i in 1..($n - 1)) { [M]::Press(0x11, 0x10, 0x57); Rest 350 }; Rest 1500; Check 'all others closed' (Kids) 1
[M]::Press(0x11, 0x10, 0x57); Rest 1500; Check 'and with the last one the window' $p.HasExited 'True'; Close-It
"$bad failed"; exit $bad
