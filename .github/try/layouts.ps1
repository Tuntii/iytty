# layouts.ps1 REF NAME COUNT: bench/stream.iyi of that commit in so many layouts, as out\NAME-k.exe (or out-WHAT)
param([string]$Ref, [string]$Name, [int]$Count, [string]$What = 'stream')
$ErrorActionPreference = 'Stop'
$here = "$PWD"
if (!(Test-Path "$here/src-$Name")) { git worktree add -q --detach "$here/src-$Name" $Ref }
Copy-Item bench/stream.iyi, bench/texts.iyi, bench/typing.iyi "$here/src-$Name/bench/"
Push-Location "$here/src-$Name"
# Its cache is made by a plain build only.
iyi build --release bench/$What.iyi -o plain.exe
$said = iyi build --release --cross-compile --emit asm,obj bench/$What.iyi -o $What | Out-String
$link = ($said -split "`r?`n" | Where-Object { $_ -match 'link\.exe' } | Select-Object -First 1)
if (!$link) { throw "no link command: $said" }
foreach ($k in 0..($Count - 1)) {
  python "$here/.github/try/shake.py" "$What.s" $k shaken.s
  & 'C:\Program Files\LLVM\bin\clang.exe' -c shaken.s -o "$What.obj"
  if ($LASTEXITCODE) {
    & 'C:\Program Files\LLVM\bin\clang.exe' -c shaken.s -o nul 2>&1 | Select-String 'shaken.s:(\d+)' | Select-Object -First 12 | ForEach-Object { $n = [int]$_.Matches[0].Groups[1].Value; "BAD $_ => $((Get-Content shaken.s -TotalCount $n)[-1])" }
    throw 'clang'
  }
  [IO.File]::WriteAllText("$PWD\link.cmd", "@$($link.Replace('%', '%%'))`r`n")
  cmd /c link.cmd
  if ($LASTEXITCODE) { throw 'link' }
  Move-Item -Force $What "$here/$(if ($What -eq 'stream') { 'out' } else { "out-$What" })/$Name-$k.exe"
}
Pop-Location
