# The core's test, Windows' own client, NVDA, and NVDA on an iytty that has not the name NVDA knows.
cmd /c "iyi build test/reader_test.iyi -o reader.exe 2>&1" | Select-Object -Last 30
if (Test-Path reader.exe) { .\reader.exe; "typed core test: $LASTEXITCODE" } else { 'typed no core test' }
if (-not (Test-Path iytty_new.exe)) { 'typed no iytty'; exit 1 }
powershell -NoProfile -ExecutionPolicy Bypass -File tools\reader.ps1 -Exe "$PWD\iytty_new.exe"; "typed client: $LASTEXITCODE"
Get-Process iytty* -ErrorAction SilentlyContinue | Stop-Process -Force
powershell -NoProfile -ExecutionPolicy Bypass -File tools\nvda.ps1 -Exe "$PWD\iytty_new.exe"; "typed nvda: $LASTEXITCODE"
(Get-Content iytty\win\access.iyi -Raw) -replace '"TermControl"', '"iytty"' | Set-Content -NoNewline iytty\win\access.iyi
cmd /c "iyi build --release iytty.iyi -o iytty_bare.exe 2>&1" | Select-Object -Last 3
powershell -NoProfile -ExecutionPolicy Bypass -File tools\nvda.ps1 -Exe "$PWD\iytty_bare.exe" -Name 'NVDA (without the name)'; "typed nvda without the name: $LASTEXITCODE"
exit 0
