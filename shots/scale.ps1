# The same trial with the fix and without it.
Copy-Item iytty_new.exe iytty_a.exe
git show HEAD:tools/scale.ps1 | Out-Null
powershell -NoProfile -ExecutionPolicy Bypass -File tools\scale.ps1 -Exe "$PWD\iytty_a.exe" | ForEach-Object { "typed with: $_" }
exit 0
