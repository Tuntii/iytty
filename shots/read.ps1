# Windows' own client, three times: it once fell over by itself.
powershell -NoProfile -ExecutionPolicy Bypass -File shots\own.ps1; "typed own client: $LASTEXITCODE"
foreach ($i in 1..3) { powershell -NoProfile -ExecutionPolicy Bypass -File tools\reader.ps1 -Exe "$PWD\iytty_new.exe"; "typed client ${i}: $LASTEXITCODE"; Get-Process iytty* -ErrorAction SilentlyContinue | Stop-Process -Force; Start-Sleep 2 }
exit 0
