cmd /c "iyi build --release test/probe.iyi -o probe.exe 2>&1" | Select-Object -Last 40
if (Test-Path probe.exe) { .\probe.exe } else { "typed no probe" }
cmd /c "iyi build test/reader_test.iyi -o reader.exe 2>&1" | Select-Object -Last 40
if (Test-Path reader.exe) { .\reader.exe; "typed reader test: $LASTEXITCODE" } else { "typed no test" }
exit 0
