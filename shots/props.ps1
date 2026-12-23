. "$PSScriptRoot\lib.ps1"
# What Windows shows of the program: its properties, with a version as a release has it.
New-Item -ItemType Directory -Force C:\src | Out-Null; Copy-Item iytty_new.exe C:\src\iytty.exe; node tools/stamp.mjs C:\src\iytty.exe 0.8.0
$v = (Get-Item C:\src\iytty.exe).VersionInfo; $v | Format-List | Out-String
Check 'as text' "$($v.ProductName) $($v.ProductVersion) $($v.FileVersion)" 'iytty 0.8.0 0.8.0'
Check 'as numbers' "$($v.FileMajorPart).$($v.FileMinorPart).$($v.FileBuildPart).$($v.FilePrivatePart) $($v.ProductMajorPart).$($v.ProductMinorPart).$($v.ProductBuildPart)" '0.8.0.0 0.8.0'
$v = (Get-Item iytty_new.exe).VersionInfo; Check 'without a release' "$($v.ProductVersion)".Trim() 'dev'
Check 'it says so itself' ((cmd /c 'C:\src\iytty.exe --version') -join '').Trim() 'iytty 0.8.0'
Backdrop 'plain'
(New-Object -ComObject Shell.Application).Namespace('C:\src').ParseName('iytty.exe').InvokeVerb('properties'); Rest 2500
Add-Type -Namespace W -Name F -MemberDefinition '[DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr FindWindowW(string c, string t);'
$h = [W.F]::FindWindowW('#32770', 'iytty.exe Properties'); if ($h -eq [IntPtr]::Zero) { $h = [W.F]::FindWindowW('#32770', 'iytty Properties') }; [M]::Shot("$out\p-0.png", 0, 0, 1920, 1080); "properties $h"; [M]::SetForegroundWindow($h) | Out-Null; Rest 500
# Its last tab but one or the last: Details.
foreach ($i in 1..5) { Shot "p-$i"; [M]::Press(0x11, 0x09); Rest 500 }
"$bad failed"; exit $bad
