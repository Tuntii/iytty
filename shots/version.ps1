. "$PSScriptRoot\lib.ps1"
$ErrorActionPreference = 'Continue'
$exe = (Resolve-Path iytty_new.exe).Path; Copy-Item $exe C:\src\iytty.exe -ErrorAction SilentlyContinue
if (-not (Test-Path C:\src\iytty.exe)) { New-Item -ItemType Directory -Force C:\src | Out-Null; Copy-Item $exe C:\src\iytty.exe }
$v = 'C:\src\iytty.exe'
Check 'not released' ("$(& $v --version | Out-String)".Trim()) 'iytty dev'
# A whole release into a repository of its own: semantic-release stamps the program.
Remove-Item -Recurse -Force C:\rel, C:\rel.git -ErrorAction SilentlyContinue
git init -q --bare -b main C:\rel.git; git init -q -b main C:\rel
Copy-Item -Recurse tools, release.config.mjs C:\rel; Copy-Item $exe C:\rel\iytty.exe
$r = Get-Content C:\rel\release.config.mjs -Raw
$cut = $r -replace '(?s)    \[\s*"@semantic-release/github".*?\n    \],\r?\n', ''
Check 'only GitHub is left out' ($cut.Length -lt $r.Length -and $cut -match 'stamp.mjs' -and $cut -notmatch 'semantic-release/github') $true
[IO.File]::WriteAllText('C:\rel\release.config.mjs', $cut)
Push-Location C:\rel
git config user.name x; git config user.email x@example.com; git remote add origin file:///C:/rel.git
git add tools release.config.mjs; git commit -qm 'fix: one'; git tag v0.7.0; git commit -q --allow-empty -m 'feat: two'; git push -q origin main v0.7.0
$env:GITHUB_ACTIONS = ''; $env:CI = ''
cmd /c "npx --yes -p semantic-release@24 -p conventional-changelog-conventionalcommits@8 semantic-release --no-ci --repository-url file:///C:/rel.git 2>&1" | Select-Object -Last 25
Pop-Location
Check 'the release says its version' ("$(C:\rel\iytty.exe --version | Out-String)".Trim()) 'iytty 0.8.0'
Copy-Item C:\rel\iytty.exe $v -Force
cmd /c "$v --version > C:\src\out.txt"; Rest 500; Check 'into a file' ("$(Get-Content C:\src\out.txt)".Trim()) 'iytty 0.8.0'
Check 'to another program' ("$(cmd /c "$v --version | findstr 0")".Trim()) 'iytty 0.8.0'
$p = Start-Process $v -ArgumentList '--version' -PassThru; Check 'it ends' ($p.WaitForExit(5000)) $true
Backdrop 'plain'; Open-It 'cmd.exe'; [M]::Type($h, '..\iytty --version'); [M]::Press(0x0D); Rest 1500; Shot 'w-cmd'; Close-It
Open-It 'powershell.exe -NoLogo'; Rest 2500; [M]::Type($h, '..\iytty --version'); [M]::Press(0x0D); Rest 1500
Shot 'w-powershell'; Close-It
"$bad failed"; exit $bad
