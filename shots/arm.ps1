. "$PSScriptRoot\lib.ps1"
# On a real Windows 11: does it open its window and run a program there? What Windows asks at the first sign-in covers the display, so the picture is of the window's own frame.
Get-Process WWAHost, CloudExperienceHostBroker, UserOOBEBroker -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; Rest 1500
function Frame([string]$name) { $r = New-Object M+R; [M]::GetClientRect($h, [ref]$r) | Out-Null; [M]::Grab($h, 0, 0, $r.Ri, $r.B); $b = New-Object Drawing.Bitmap $r.Ri, $r.B; foreach ($y in 0..($r.B - 1)) { foreach ($x in 0..($r.Ri - 1)) { $b.SetPixel($x, $y, [Drawing.Color]::FromArgb(255, [Drawing.Color]::FromArgb([M]::Px($x, $y)))) } }; $b.Save("$out\$name.png"); "frame $name" }
Backdrop 'plain'; Open-It 'cmd.exe'; [M]::Type($h, "ver`r"); Rest 1500; Shot 'w-11'; Frame 'f-11'; $p.Refresh(); "$($p.PrivateMemorySize64 / 1MB) MB"; Close-It
Open-It 'powershell.exe -NoLogo -NoProfile' 'background-opacity = 0.8'; Rest 4000; Shot 'w-11-clear'; Frame 'f-11-clear'; Close-It
"$bad failed"; exit $bad
