# Is a second display to be had on GitHub's machine?
$ErrorActionPreference = 'Continue'; [Net.ServicePointManager]::SecurityProtocol = 'Tls12'; $ProgressPreference = 'SilentlyContinue'
$t = New-Item -ItemType Directory -Force "$env:TEMP\vdd" | ForEach-Object FullName
Invoke-WebRequest -UseBasicParsing https://github.com/VirtualDrivers/Virtual-Display-Driver/releases/download/26.12.3/VirtualDisplayDriver-x64.Driver.Only.zip -OutFile $t\d.zip
Invoke-WebRequest -UseBasicParsing https://github.com/nefarius/nefcon/releases/download/v1.21.1/nefcon_v1.21.1.zip -OutFile $t\n.zip
Expand-Archive $t\d.zip $t\d -Force; Expand-Archive $t\n.zip $t\n -Force
$inf = Get-ChildItem $t\d -Recurse -Filter MttVDD.inf | Select-Object -First 1; $cat = Get-ChildItem $t\d -Recurse -Filter *.cat | Select-Object -First 1
New-Item -ItemType Directory -Force C:\VirtualDisplayDriver | Out-Null; Get-ChildItem $t\d -Recurse -Filter vdd_settings.xml | Select-Object -First 1 | Copy-Item -Destination C:\VirtualDisplayDriver
$c = New-Object Security.Cryptography.X509Certificates.X509Certificate2Collection; $c.Import([IO.File]::ReadAllBytes($cat.FullName))
foreach ($x in $c) { "typed certificate $($x.Subject)"; foreach ($s in 'TrustedPublisher', 'Root') { $st = New-Object Security.Cryptography.X509Certificates.X509Store $s, 'LocalMachine'; $st.Open('ReadWrite'); $st.Add($x); $st.Close() } }
$nef = Get-ChildItem $t\n -Recurse -Filter nefconc.exe | Where-Object FullName -match 'x64' | Select-Object -First 1; "typed nefcon $($nef.FullName)"
$j = Start-Job { & $using:nef.FullName install $using:inf.FullName 'Root\MttVDD' 2>&1; "code $LASTEXITCODE" }; if (-not (Wait-Job $j -Timeout 90)) { 'typed the install hangs' }; Receive-Job $j | ForEach-Object { "typed $_" }
Start-Sleep 8
Get-CimInstance Win32_PnPEntity | Where-Object { $_.Name -match 'Virtual Display|Mtt|Monitor|VDD|Display' } | ForEach-Object { "typed device $($_.Name): $($_.Status) $($_.ConfigManagerErrorCode)" }
Add-Type -AssemblyName System.Windows.Forms; "typed displays before: $([Windows.Forms.Screen]::AllScreens | ForEach-Object { "$($_.DeviceName) $($_.Bounds)" })"
Start-Process DisplaySwitch.exe /extend; Start-Sleep 6
powershell -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; 'typed displays after: ' + (([Windows.Forms.Screen]::AllScreens | ForEach-Object { `$_.DeviceName + ' ' + `$_.Bounds }) -join '; ')"
Get-CimInstance Win32_VideoController | ForEach-Object { "typed video $($_.Name) $($_.CurrentHorizontalResolution)x$($_.CurrentVerticalResolution) $($_.Status)" }
exit 0
