param([string]$Exe); $env:APPDATA = "$env:TEMP\h"; New-Item -ItemType Directory -Force "$env:APPDATA\iytty", "$env:USERPROFILE\Belge" | Out-Null
foreach ($f in '~', '~\Belge', '~/Belge', 'C:/Users') {
  "updates = off`nconfirm-close = off`nstart-folder = $f" | Out-File -Encoding ascii "$env:APPDATA\iytty\settings.txt"; Remove-Item "$env:TEMP\cd.txt" -ErrorAction SilentlyContinue
  $p = Start-Process $Exe -ArgumentList 'cmd.exe /c cd > %TEMP%\cd.txt & ping -n 4 127.0.0.1 >nul' -PassThru; Start-Sleep 3; "     ${f}: $(Get-Content "$env:TEMP\cd.txt" -ErrorAction SilentlyContinue)"; if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force }
}
