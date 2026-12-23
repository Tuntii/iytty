# What a window holds two seconds after it opened, with parts of it left out.
. "$PSScriptRoot\lib.ps1"
$i = 0
function Look-At([string]$what, [string]$exe, [string]$settings) {
  $script:i++; $d = "$env:TEMP\mem$i"; New-Item -ItemType Directory -Force "$d\iytty" | Out-Null
  if ($settings) { [IO.File]::WriteAllText("$d\iytty\settings.txt", $settings) }
  [M]::Open($exe, 'cmd.exe /k prompt $g$g$g$g$g', $d) | Out-Null; Start-Sleep 2; "typed ${what}: $([M]::Memory())"; [M]::Kill()
}
$new = "$PWD\iytty_new.exe"
if (-not (Test-Path base)) { git worktree add -q base v0.7.0 }; $a = Start-Process iyi -ArgumentList 'build --release iytty.iyi -o ..\iytty_old.exe' -PassThru -NoNewWindow -WorkingDirectory base; $h_ = $a.Handle; $a.WaitForExit()
foreach ($k in 1, 2) {
  Look-At 'old' "$PWD\iytty_old.exe" ''
  Look-At 'new' $new ''
  Look-At 'no bar' $new 'title-bar = auto'
  Look-At 'no heart' $new 'heart = off'
  Look-At 'no round corners' $new 'window-radius = 0'
  $env:NOSHADOW = '1'; Look-At 'no shadow' $new ''; Look-At 'no bar, corners, shadow' $new "title-bar = auto`nwindow-radius = 0"; $env:NOSHADOW = $null
}
