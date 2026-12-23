& iyi build --release test/find_test.iyi -o times.exe 2>&1 | Select-Object -Last 5
foreach ($i in 1..3) { & .\times.exe }; exit $LASTEXITCODE
