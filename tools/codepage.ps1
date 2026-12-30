# Not to be merged. Does cmd show UTF-8 after chcp 65001, in Windows' own console and in iytty?
param([string]$Exe)
$ErrorActionPreference = 'Stop'; $at = "$env:TEMP\codepage"; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null; $at = (Get-Item $at).FullName
$word = "$([char]0xE7)ay oca$([char]0x11F)$([char]0x131)"; [IO.File]::WriteAllText("$at\text.txt", "$word`r`n", (New-Object Text.UTF8Encoding $false))
function Codes([string]$s) { ($s.ToCharArray() | ForEach-Object { '{0:X4}' -f [int]$_ }) -join ' ' }
"$((Get-CimInstance Win32_OperatingSystem).Caption) $([Environment]::OSVersion.Version), want: $(Codes $word)"
Get-Item "$env:SystemRoot\System32\chcp.com", "$env:SystemRoot\System32\cmd.exe" | ForEach-Object { "$($_.Name) $($_.VersionInfo.FileVersionRaw)" }
# In one line, as it was tried, and in two.
$ways = [ordered]@{ one = 'chcp 65001 >nul & cls & type text.txt'; two = "chcp 65001`rcls`rtype text.txt" }
# Windows' own: a program in it reads what is on the screen.
@'
$ui = $Host.UI.RawUI; $o = @()
foreach ($w in 'chcp 65001 >nul & type text.txt', 'chcp 65001 >nul') {
  chcp.com 437 | Out-Null; Clear-Host; if ($w -notmatch 'type') { cmd /c $w; cmd /c 'type text.txt' } else { cmd /c $w }
  $b = $ui.GetBufferContents((New-Object Management.Automation.Host.Rectangle 0, 0, 30, 1)); $o += -join (0..29 | ForEach-Object { $b[0, $_].Character })
}
[IO.File]::WriteAllLines("$PWD\own.txt", $o)
'@ | Out-File -Encoding utf8 "$at\own.ps1"
$c = Start-Process conhost.exe -ArgumentList "powershell.exe -NoProfile -ExecutionPolicy Bypass -File own.ps1" -WorkingDirectory $at -PassThru; foreach ($i in 1..60) { if (Test-Path "$at\own.txt") { break }; Start-Sleep -Milliseconds 500 }; Start-Sleep 1
Get-Content "$at\own.txt" -Encoding UTF8 | ForEach-Object { "Windows' own console: $(Codes $_.Trim())" }
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, WindowsBase
Add-Type ([regex]::Match((Get-Content "$PSScriptRoot\long.ps1" -Raw), "(?s)Add-Type @'\r?\n(.*?)\r?\n'@").Groups[1].Value)
"updates = off`nconfirm-close = off`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"; $env:APPDATA = $at
foreach ($way in $ways.Keys) {
  $p = Start-Process $Exe -ArgumentList 'cmd.exe /k prompt $g' -WorkingDirectory $at -PassThru
  foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $h = [Desk]::Find($p.Id); if ($h -ne [IntPtr]::Zero) { break } }; Start-Sleep 2
  $t = [Windows.Automation.AutomationElement]::FromHandle($h).FindFirst('Children', (New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::ClassNameProperty), 'TermControl')).GetCurrentPattern([Windows.Automation.TextPattern]::Pattern)
  foreach ($line in $ways[$way].Split("`r")) { [Desk]::Type($h, "$line`r"); Start-Sleep 2 }
  $got = $t.DocumentRange.GetText(-1) -split "`r?`n" | Where-Object { $_ -match 'ay oca' } | Select-Object -First 1; "iytty, in $way`: $(Codes "$got".Trim())"
  [Desk]::Type($h, "cls & chcp`r"); Start-Sleep 2; "iytty says: $($t.DocumentRange.GetText(-1).Trim() -replace '\s+', ' ')"
  Stop-Process -Id $p.Id -Force
}
