# layouts.ps1 REF NAME COUNT: bench/stream.iyi of that commit in so many layouts, as out\NAME-k.exe
param([string]$Ref, [string]$Name, [int]$Count)
$ErrorActionPreference = 'Stop'
$here = "$PWD"
git worktree add -q --detach "$here/src-$Name" $Ref
Copy-Item bench/stream.iyi, bench/texts.iyi "$here/src-$Name/bench/"
Push-Location "$here/src-$Name"
# Its cache is made by a plain build only.
iyi build --release bench/stream.iyi -o plain.exe
$said = iyi build --release --cross-compile --emit asm,obj bench/stream.iyi -o stream | Out-String
$link = ($said -split "`r?`n" | Where-Object { $_ -match 'link\.exe' } | Select-Object -First 1)
if (!$link) { throw "no link command: $said" }
foreach ($k in 0..($Count - 1)) {
  python "$here/.github/try/shake.py" stream.s $k shaken.s
  & 'C:\Program Files\LLVM\bin\clang.exe' -c shaken.s -o stream.obj
  if ($LASTEXITCODE) { throw 'clang' }
  [IO.File]::WriteAllText("$PWD\link.cmd", "@$link`r`n")
  cmd /c link.cmd
  if ($LASTEXITCODE) { throw 'link' }
  Move-Item -Force stream "$here/out/$Name-$k.exe"
}
Pop-Location
