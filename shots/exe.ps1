New-Item -ItemType Directory -Force out | Out-Null; Copy-Item iytty_new.exe out\iytty.exe
& .\out\iytty.exe --version | Out-String; Get-FileHash out\iytty.exe | Format-List | Out-String; exit 0
