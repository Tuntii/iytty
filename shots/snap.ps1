. "$PSScriptRoot\lib.ps1"
$out = "$PWD\out"; New-Item -ItemType Directory -Force $out | Out-Null
$env:SEE = '1'
$p = [M]::Start("$PWD\iytty_new.exe", 'cmd.exe', "$env:TEMP\none", $null); Start-Sleep 3
$h = $p.MainWindowHandle; if ($h -eq 0) { $p.Refresh(); $h = $p.MainWindowHandle }
[M]::SetForegroundWindow($h) | Out-Null; Start-Sleep -m 500
[M]::Shot("$out\s-0.png", 0, 0, 1100, 800)
[M]::Press(0x5B, 0x25); Start-Sleep 2; [M]::Shot("$out\s-1.png", 0, 0, 1100, 1080)
[M]::Press(0x1B); Start-Sleep 2; [M]::Shot("$out\s-2.png", 0, 0, 1100, 1080)
$p.CloseMainWindow() | Out-Null; Start-Sleep 2
if (Test-Path seen.txt) {
$was = ''; $k = 0
Get-Content seen.txt | ForEach-Object { $k++; $c = ($_ -split '-> ')[1]; if ($c -ne $was) { "seen $k $_" }; $was = $c }
'last:'; Get-Content seen.txt | Select-Object -Last 70 | ForEach-Object { "seen $_" }
}
if (-not $p.HasExited) { $p.Kill() }
