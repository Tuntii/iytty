param($part)
. "$PSScriptRoot\lib.ps1"
# Pictures for the site: a made-up project, both themes, at 200%.
function Say-It([string]$s) { [M]::Type($h, $s); Rest 200; [M]::Press(0x0D); Rest 700 }
function New-Tab { [M]::Press(0x11, 0x10, 0x54); Rest 2200 }
function Place { [M]::SetWindowPos($h, [IntPtr]::Zero, 40, 20, 0, 0, 0x5) | Out-Null; [M]::SetForegroundWindow($h) | Out-Null; [M]::Mouse(1900, 1060, 0); Rest 500 }
# The window alone, or with some of what is around it.
function Take([string]$name, [int]$m = 0, [int]$w = 0, [int]$hh = 0) {
  Rest 200; $r = New-Object M+R; [M]::GetWindowRect($h, [ref]$r) | Out-Null
  if (-not $w) { $w = $r.Ri - $r.L; $hh = $r.B - $r.T }
  [M]::Shot("$out\$name.png", $r.L - $m, $r.T - $m, $w + 2 * $m, $hh + 2 * $m); "shot $name $w $hh" }
function Open-At([string]$command, [string]$settings) { Open-It $command "$settings`nupdates = off" 'C:\src\garden'; Place }
$git = 'C:\Program Files\Git'; $env:Path = "$git\cmd;$git\usr\bin;$env:Path"; $env:PYTHONDONTWRITEBYTECODE = '1'
New-Item -ItemType Directory -Force C:\src\garden | Out-Null; Push-Location C:\src\garden
$ErrorActionPreference = 'Continue'
git config --global core.pager cat; git config --global core.autocrlf false; git config --global user.name garden; git config --global user.email garden@example.com; git config --global advice.detachedHead false
git init -q -b main . 2>$null
function Put([string]$f, [string]$t) { [IO.File]::WriteAllText("C:\src\garden\$f", ($t -replace "`r`n", "`n")) }
function Commit([string]$m) { git add -A 2>$null; git commit -qm $m 2>$null }
Put 'README.md' "# garden`n`nSays which plants want water today.`n"; Commit 'Say what the garden is for'
$head = @'
"""Which plants want water today?"""

PLANTS = {
    # name: days between two waterings
    "basil": 1,
    "tomato": 2,
    "lavender": 7,
}


'@
Put 'garden.py' ($head + @'
def thirsty(days):
    """All plants that waited long enough."""
    return [p for p, n in PLANTS.items()
            if days >= n]
'@ + "`n"); Commit 'Find the plants that want water'
$tests = @'
import unittest

from garden import thirsty


class Garden(unittest.TestCase):
    def test_basil_every_day(self):
        self.assertEqual(thirsty(1), ["basil"])

    def test_lavender_once_a_week(self):
        self.assertIn("lavender", thirsty(7))

    def test_nothing_right_after_rain(self):
        self.assertEqual(thirsty(0), [])
'@
Put 'test_garden.py' ($tests + "`n"); Commit 'Test it with rain and without'
Put 'garden.py' ($head + @'
def thirsty(days, hot=False):
    """All plants that waited long enough."""
    # A hot day counts twice.
    waited = days * 2 if hot else days
    return [p for p, n in PLANTS.items()
            if waited >= n]


if __name__ == "__main__":
    for plant in thirsty(2):
        print("Water the", plant)
'@ + "`n"); Commit 'Count a hot day twice'
Put 'README.md' "# garden`n`nSays which plants want water today, and which can wait.`n"
Pop-Location; $ErrorActionPreference = 'Stop'
@'
syntax on
set bg=dark t_Co=16 nu ls=0 nowrap so=0 title titlestring=garden.py\ -\ VIM
let &t_ts = "\e]0;"
let &t_fs = "\x07"
hi Comment ctermfg=2
hi LineNr ctermfg=3
hi String ctermfg=6
hi Constant ctermfg=6
norm 1Gzt
'@ | Set-Content C:\v.vim
(Get-Content C:\v.vim) -replace 'bg=dark', 'bg=light' | Set-Content C:\vl.vim
$scale = [M]::Scale(200); $scale; Rest 2500; Backdrop 'plain'
$ps = 'powershell.exe -NoLogo -NoProfile'
$look = @{ dark = "theme = iytty"; light = "theme = iytty-light" }
foreach ($t in 'dark', 'light') {
  $base = "$($look[$t])`nshell = $ps"; $v = if ($t -eq 'dark') { 'C:/v.vim' } else { 'C:/vl.vim' }
  if ($part -eq 'windows') {
  # Tabs: one at its prompt, an editor, one that is done meanwhile.
  foreach ($size in @(@('wide', 88, 20), @('phone', 44, 19))) {
    Open-At $ps "$base`nwindow-columns = $($size[1])`nwindow-rows = $($size[2])"
    New-Tab; Say-It "vim -n -S $v garden.py"; Rest 1500
    if ($size[0] -eq 'wide') { New-Tab; Say-It 'Start-Sleep 3' }
    [M]::Press(0x11, 0x12, 0x31); Rest 4500
    Say-It 'cls'; Say-It 'git log --oneline'; if ($size[0] -eq 'wide') { Say-It 'git diff --stat' }; Say-It 'python garden.py'; Say-It 'python -m unittest'; Rest 2500
    Take "tabs-$($size[0])-$t"; Close-It
    # Panes: the editor, its tests, git.
    Open-At $ps "$base`nwindow-columns = $($size[1])`nwindow-rows = $($size[2])"
    Say-It "vim -n -S $v garden.py"; Rest 1500
    if ($size[0] -eq 'wide') { [M]::Press(0x12, 0x10, 0xBB) } else { [M]::Press(0x12, 0x10, 0xBD) }; Rest 2500; Say-It 'cls'
    if ($size[0] -eq 'wide') { [M]::Press(0x12, 0x10, 0xBD); Rest 2500; Say-It 'cls'; Say-It 'git status -sb'; Say-It 'git log --oneline -3'; [M]::Press(0x12, 0x26); Rest 400 }
    Say-It 'python garden.py'; Say-It 'python -m unittest'; Rest 2500; Take "panes-$($size[0])-$t"; Close-It
  }
  # Cards.
  Open-At $ps "$base`nwindow-columns = 88`nwindow-rows = 20`npane-style = card"
  Say-It "vim -n -S $v garden.py"; Rest 1500; [M]::Press(0x12, 0x10, 0xBB); Rest 2500; Say-It 'cls'; Say-It 'git log --oneline'; Say-It 'python garden.py'; Rest 1200; Take "cards-$t"; Close-It
  }
  if ($part -eq 'menu') {
  # The menu of shells, with two distributions as Windows lists them.
  $l = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Lxss'; New-Item -Force $l | Out-Null; $i = 0
  foreach ($d in 'Ubuntu', 'Debian') { $i++; $g = "{0000000$i-0000-0000-0000-000000000000}"; New-Item -Force "$l\$g" | Out-Null; Set-ItemProperty "$l\$g" DistributionName $d; Set-ItemProperty "$l\$g" State 1 -Type DWord; Set-ItemProperty "$l\$g" Flags 15 -Type DWord }
  Set-ItemProperty $l DefaultDistribution '{00000001-0000-0000-0000-000000000000}'
  Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, WindowsBase
  Open-At $ps "$base`nwindow-columns = 72`nwindow-rows = 16"
  Say-It 'cls'; Say-It 'git log --oneline'; Say-It 'python garden.py'; Rest 1500
  $w = [Windows.Automation.AutomationElement]::FromHandle($h); $b = $w.FindFirst('Descendants', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::NameProperty), 'Open profile menu')).Current.BoundingRectangle
  [M]::Click([int]($b.X + $b.Width / 2), [int]($b.Y + $b.Height / 2)); Rest 700; [M]::Mouse([int]($b.X), [int]($b.Y + 130), 0); Rest 500; Take "menu-$t"; Close-It
  }
  if ($part -eq 'heart') {
  Open-At $ps "$base`nwindow-columns = 32`nwindow-rows = 8"
  Say-It 'cls'; Say-It 'git status -s'; Rest 1500; Take "face-idle-$t"
  Say-It 'cls'; Say-It 'sleep 5'; Rest 1200; Take "face-busy-$t"; Rest 5000
  Say-It 'cls'; Say-It 'git pusj'; Rest 2500; Take "face-failed-$t"; Close-It
  }
  if ($part -eq 'small') {
  # The heart: at the prompt, busy, after a command that failed.
  Open-At $ps "$base`nwindow-columns = 60`nwindow-rows = 14"
  Say-It 'cls'; Say-It 'python garden.py'; Rest 1500; Take "heart-idle-$t" 0 620 330
  Say-It 'cls'; Say-It 'ping -n 5 127.0.0.1 >$null'; Rest 1200; Take "heart-busy-$t" 0 620 330; Rest 5000
  Say-It 'cls'; Say-It 'git pusj'; Rest 2500; Take "heart-failed-$t" 0 620 330
  # Several lines to paste.
  Say-It 'cls'; [Windows.Forms.Clipboard]::SetText("git add README.md`r`ngit commit -m `"Say what can wait`"`r`ngit push`r`n"); [M]::Press(0x11, 0x10, 0x56); Rest 900; Take "paste-$t"; [M]::Press(0x1B); Rest 400
  # Closing while something runs.
  Say-It 'cls'; Say-It 'ping -n 60 127.0.0.1'; Rest 1500; [M]::Press(0x11, 0x10, 0x57); Rest 900; Take "close-$t"; [M]::Press(0x1B); Rest 400; Close-It
  # Finding.
  Open-At $ps "$base`nwindow-columns = 72`nwindow-rows = 16"
  Say-It 'cls'; Say-It 'Get-Content garden.py'; Rest 800; [M]::Press(0x11, 0x10, 0x46); Rest 600; [M]::Type($h, 'plant'); Rest 900; Take "find-$t"; Close-It
  }
}
if ($part -eq 'small') {
  foreach ($t in 'iytty', 'catppuccin-mocha', 'dracula', 'gruvbox-dark', 'nord', 'one-half-dark', 'solarized-dark', 'tokyo-night', 'iytty-light', 'catppuccin-latte', 'gruvbox-light', 'one-half-light', 'solarized-light') {
    Open-At $ps "theme = $t`nshell = $ps`nwindow-columns = 36`nwindow-rows = 8"; Say-It 'cls'; Say-It 'git log --oneline -2'; Say-It 'git diff -U0'; Rest 700; Take "theme-$t"; Close-It }
}
if ($part -eq 'clear') {
  # Something to look through at: hills in the evening.
  $script:back.Close(); $f = New-Object Windows.Forms.Form -Property @{ FormBorderStyle = 'None'; StartPosition = 'Manual'; ShowInTaskbar = $false; AutoScaleMode = 'None'; Text = 'hills' }
  $f.Bounds = New-Object Drawing.Rectangle 0, 0, 1920, 1080; $b = New-Object Drawing.Bitmap 1920, 1080; $g = [Drawing.Graphics]::FromImage($b); $g.SmoothingMode = 'AntiAlias'
  $all = New-Object Drawing.Rectangle 0, 0, 1920, 1080
  $sky = New-Object Drawing.Drawing2D.LinearGradientBrush $all, ([Drawing.Color]::FromArgb(0x5B, 0x86, 0x97)), ([Drawing.Color]::FromArgb(0xF6, 0xC9, 0x8C)), 90; $g.FillRectangle($sky, $all)
  $g.FillEllipse((New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb(0xFF, 0xF3, 0xD6))), 1330, 330, 210, 210)
  $hills = @(@(560, 70, 310, 0.4, 0x9A, 0xA8, 0x9A), @(660, 90, 240, 1.9, 0x6B, 0x8B, 0x84), @(780, 80, 330, 3.3, 0x3F, 0x6B, 0x69), @(910, 60, 270, 5.0, 0x1F, 0x46, 0x4A))
  foreach ($c in $hills) { $pts = @(New-Object Drawing.PointF 0, 1080); for ($x = 0; $x -le 1920; $x += 12) { $pts += New-Object Drawing.PointF $x, ($c[0] + $c[1] * [Math]::Sin($x / $c[2] + $c[3]) + $c[1] * 0.35 * [Math]::Sin($x / $c[2] * 2.3 + $c[3])) }; $pts += New-Object Drawing.PointF 1920, 1080
    $g.FillPolygon((New-Object Drawing.SolidBrush ([Drawing.Color]::FromArgb($c[4], $c[5], $c[6]))), [Drawing.PointF[]]$pts) }
  $f.BackgroundImage = $b; $f.Show(); $f.SendToBack(); Rest 500
  foreach ($blur in 'off', 'on') { foreach ($t in 'dark', 'light') {
    Open-It $ps "$($look[$t])`nshell = $ps`nwindow-columns = 72`nwindow-rows = 17`nbackground-opacity = $(if ($blur -eq 'on') { 0.6 } else { 0.72 })`nbackground-blur = $blur" 'C:\src\garden'
    [M]::SetWindowPos($h, [IntPtr]::Zero, 230, 130, 0, 0, 0x5) | Out-Null; [M]::SetForegroundWindow($h) | Out-Null; [M]::Mouse(1900, 1060, 0); Rest 500
    Say-It 'cls'; Say-It 'git log --oneline'; Say-It 'python garden.py'; Rest 1500; Take "clear-$blur-$t" 90; Close-It } }
}
"$bad failed"
