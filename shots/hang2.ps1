. "$PSScriptRoot\lib.ps1"
$cdb = Get-ChildItem 'C:\Program Files (x86)\Windows Kits\10\Debuggers\x64\cdb.exe', 'C:\Program Files\Windows Kits\10\Debuggers\x64\cdb.exe' -ErrorAction SilentlyContinue | Select-Object -First 1
"typed cdb: $cdb"; Get-ChildItem *.pdb | ForEach-Object { "typed $($_.Name)" }
$none = "$env:TEMP\none"; New-Item -ItemType Directory -Force $none | Out-Null; [IO.File]::WriteAllText("$PWD\small.txt", "one`r`ntwo"); $shown = 0
foreach ($i in 1..12) { $q = [M]::Start("$PWD\iytty_new.exe", '"C:\Program Files\Git\usr\bin\cat.exe" small.txt', $none, $null); if ($q.WaitForExit(4000)) { "typed run ${i}: over"; continue }
  "typed run ${i}: hung"; if ($shown -lt 2 -and $cdb) { $shown++; $ErrorActionPreference = 'Continue'; & $cdb -p $q.Id -pv -y "$PWD" -c '.symfix+; ~*k 30; !handle 0 0; q' 2>&1 | ForEach-Object { "typed   $_" }; $ErrorActionPreference = 'Stop' }
  Stop-Process -Id $q.Id -Force }
