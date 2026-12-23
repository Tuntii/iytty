powershell -NoProfile -ExecutionPolicy Bypass -File tools\reader.ps1 -Exe "$PWD\iytty_new.exe"; "typed client: $LASTEXITCODE"; exit $LASTEXITCODE
