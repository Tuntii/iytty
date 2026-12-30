# Not to be merged. How many Linux shells WSL 1 gives consoles of their own to, without iytty.
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
$at = "$env:TEMP\many-wsl"; New-Item -ItemType Directory -Force $at | Out-Null; $at = (Get-Item $at).FullName; $out = '/mnt/' + $at.Substring(0, 1).ToLower() + $at.Substring(2).Replace('\', '/')
$root = 'alpine-minirootfs-3.25.1-x86_64.tar.gz'
curl.exe -fsSL --retry 5 --retry-all-errors -o "$at\$root" "https://dl-cdn.alpinelinux.org/alpine/v3.25/releases/x86_64/$root"
if ((Get-FileHash "$at\$root").Hash -ne 'b1382140c8e6c1b83d2aa7a1e2f1ea96d049110e9e75f79ea64af63ec0fa5a53') { throw "$root is another file" }
wsl.exe --import iytty-many "$at\linux" "$at\$root" --version 1 | Out-Null; if ($LASTEXITCODE) { throw 'WSL takes no distribution' }
[IO.File]::WriteAllText("$at\one.sh", "tty > '$out/'`$1.ran`nsleep 90`n")
foreach ($i in 1..100) { Start-Process conhost.exe -ArgumentList "wsl.exe -d iytty-many -- sh $out/one.sh $i" -WindowStyle Minimized; Start-Sleep -Milliseconds 100 }
Start-Sleep 25; $all = @([IO.Directory]::GetFiles($at, '*.ran')); $ttys = @($all | ForEach-Object { [IO.File]::ReadAllText($_).Trim() } | Sort-Object -Unique)
"without iytty: $(@(Get-Process wsl).Count) wsl.exe, $($all.Count) of 100 shells ran, on $($ttys.Count) terminals"
exit 0
