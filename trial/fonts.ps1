# Puts four fonts for code on the machine.
$ErrorActionPreference = 'Stop'
$all = @(
  'https://github.com/microsoft/cascadia-code/releases/download/v2407.24/CascadiaCode-2407.24.zip',
  'https://github.com/tonsky/FiraCode/releases/download/6.2/Fira_Code_v6.2.zip',
  'https://github.com/JetBrains/JetBrainsMono/releases/download/v2.304/JetBrainsMono-2.304.zip',
  'https://github.com/i-tu/Hasklig/releases/download/v1.2/Hasklig-1.2.zip')
$i = 0
foreach ($u in $all) { $i++; curl.exe -fsSL --retry 5 -o "f$i.zip" $u; Expand-Archive "f$i.zip" "f$i" }
$files = 'f1\ttf\CascadiaCode.ttf', 'f1\ttf\CascadiaCodeItalic.ttf', 'f1\ttf\CascadiaMono.ttf', 'f2\ttf\FiraCode-Regular.ttf', 'f2\ttf\FiraCode-Bold.ttf', 'f3\fonts\ttf\JetBrainsMono-Regular.ttf', 'f3\fonts\ttf\JetBrainsMono-Bold.ttf', 'f4\TTF\Hasklig-Regular.ttf'
foreach ($f in $files) {
  $g = Get-Item $f; Copy-Item $g C:\Windows\Fonts -ErrorAction SilentlyContinue
  Set-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts' "$($g.BaseName) (TrueType)" $g.Name
}
