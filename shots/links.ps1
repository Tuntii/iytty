. "$PSScriptRoot\lib.ps1"
$e = [string][char]27
function Link([string]$to, [string]$says) { "$e]8;;$to$e\$says$e]8;;$e\" }
$long = 'https://example.com/iytty-long/' + ('0123456789' * 13) + '/end'
$text = @("The notes are at https://example.com/iytty-plain, and here:", "  $(Link 'https://example.com/iytty-named?a=1&b=2' 'Release notes of iytty')",
  "  $(Link 'https://example.com/iytty-other' 'https://github.com/Tuntii/iytty')  says one thing and leads to another",
  "  $(Link 'file:///C:/Windows/System32/calc.exe' 'A program')  is no link", $long, "The last line of them, with some words") -join "`r`n"
New-Item -ItemType Directory -Force C:\src\iytty | Out-Null; [IO.File]::WriteAllText('C:\src\iytty\links.txt', $text + "`r`n", (New-Object Text.UTF8Encoding $false))
# The middle of a cell on the display: 9x19 pixels each, the first at 16, 52 of the window.
function Over([int]$col, [int]$row, [uint32]$do = 0) { [M]::Mouse(120 + 16 + 9 * $col + 4, 90 + 52 + 19 * $row + 9, $do); Rest 120 }
function Click-It([int]$col, [int]$row) { Over $col $row; Over $col $row 2; Over $col $row 4 }
function Front { [M]::SetForegroundWindow($h) | Out-Null; Rest 400 }
# Whether the browser was asked for it, and puts the browser away.
function Opened([string]$what, [int]$ms = 12000) {
  $s = [Diagnostics.Stopwatch]::StartNew(); $got = 'no'
  while ($s.ElapsedMilliseconds -lt $ms) { $c = Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -and $_.CommandLine.Contains($what) }; if ($c) { $got = 'yes'; $script:line = @($c)[0].CommandLine; break }; Rest 300 }
  Get-Process msedge, iexplore, chrome, firefox -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; Rest 500; Front; $got
}
$ctrl = 0x11; $shift = 0x10
Backdrop 'plain'; Open-It 'cmd.exe /k prompt $g$s'; [M]::Type($h, 'chcp 65001 & cls & type links.txt'); [M]::Press(0x0D); Rest 1500
Over 25 0; Shot 'l-none'
[M]::Key($ctrl, $false); Rest 200; Shot 'l-plain'; Over 8 1; Shot 'l-named'; Over 10 2; Shot 'l-other'; Over 10 5; Shot 'l-long'; Over 5 3; Shot 'l-file'
Click-It 5 3; [M]::Key($ctrl, $true); Rest 1500
Check 'a program is not started' @(Get-Process calc*, win32calc -ErrorAction SilentlyContinue).Count 0
Click-It 25 0; Check 'no Ctrl, no browser' (Opened 'iytty-plain' 2500) 'no'
foreach ($t in @(@(25, 0, 'https://example.com/iytty-plain'), @(8, 1, 'https://example.com/iytty-named?a=1&b=2'), @(10, 2, 'https://example.com/iytty-other'), @(10, 5, $long))) {
  Over $t[0] $t[1]; [M]::Key($ctrl, $false); Rest 200; Click-It $t[0] $t[1]; [M]::Key($ctrl, $true); Check "opened: $($t[2].Substring(0, 30))" (Opened $t[2]) 'yes'; $line }
Shot 'l-after'
# Three clicks: the whole line, over both its rows.
foreach ($row in 0, 4) { Rest 900; Over 20 $row; foreach ($i in 1..3) { [M]::Click(120 + 16 + 9 * 20 + 4, 90 + 52 + 19 * $row + 9) }; Rest 200; if ($row -eq 0) { Shot 'l-line' }
  [M]::Press($ctrl, $shift, 0x43); Rest 400; Check "three clicks, row $row" ([Windows.Forms.Clipboard]::GetText()) $text.Split("`n")[$row].Trim() }
Rest 900; [M]::Click(120 + 16 + 9 * 5 + 4, 90 + 52 + 9); [M]::Click(120 + 16 + 9 * 5 + 4, 90 + 52 + 9); [M]::Press($ctrl, $shift, 0x43); Rest 400; Check 'two clicks: a word' ([Windows.Forms.Clipboard]::GetText()) 'notes'
Close-It
# A program that has the mouse keeps it; with Shift it is iytty's.
[IO.File]::WriteAllText('C:\src\iytty\plain.txt', $text.Split("`n")[0].Trim() + "`n")
Open-It '"C:\Program Files\Git\usr\bin\vim.exe" -u NONE -c "set mouse=a" plain.txt' 'theme = iytty-light'; Rest 1500
Over 25 0; [M]::Key($ctrl, $false); Rest 200; Shot 'l-vim'; Click-It 25 0; [M]::Key($ctrl, $true); Check 'vim has the mouse' (Opened 'iytty-plain' 2500) 'no'
# It looked for a tag, as its Ctrl and click does, and says that there is none.
Shot 'l-vim-tag'; [M]::Press(0x0D); Rest 500
Over 25 0; [M]::Key($shift, $false); [M]::Key($ctrl, $false); Rest 200; Shot 'l-vim-shift'; Click-It 25 0; [M]::Key($ctrl, $true); [M]::Key($shift, $true); Check 'with Shift it is iytty''s' (Opened 'iytty-plain') 'yes'
Close-It
Open-It 'cmd.exe /k prompt $g$s' 'theme = iytty-light'; [M]::Type($h, 'chcp 65001 & cls & type links.txt'); [M]::Press(0x0D); Rest 1500
Over 10 2; [M]::Key($ctrl, $false); Rest 200; Shot 'l-light'; [M]::Key($ctrl, $true); Close-It
"$bad failed"; exit $bad
