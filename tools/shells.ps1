# Not to be merged. So many real shells in one window: PowerShell, or Linux in WSL.
param([string]$Exe, [int]$Panes = 100, [ValidateSet('powershell', 'wsl')][string]$Shell = 'powershell')
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
Add-Type ([regex]::Match((Get-Content "$PSScriptRoot\long.ps1" -Raw), "(?s)Add-Type @'\r?\n(.*?)\r?\n'@").Groups[1].Value)
$at = "$env:TEMP\iytty-shells"; Remove-Item $at -Recurse -Force -ErrorAction SilentlyContinue; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null
$at = (Get-Item $at).FullName; $run = 'powershell.exe -NoLogo -NoProfile'; $out = $at
if ($Shell -eq 'wsl') {
  $root = 'alpine-minirootfs-3.25.1-x86_64.tar.gz'
  curl.exe -fsSL --retry 5 --retry-all-errors -o "$at\$root" "https://dl-cdn.alpinelinux.org/alpine/v3.25/releases/x86_64/$root"
  if ((Get-FileHash "$at\$root").Hash -ne 'b1382140c8e6c1b83d2aa7a1e2f1ea96d049110e9e75f79ea64af63ec0fa5a53') { throw "$root is another file" }
  wsl.exe --import iytty-many "$at\linux" "$at\$root" --version 1 | Out-Null; if ($LASTEXITCODE) { throw 'WSL takes no distribution' }
  $run = 'wsl.exe -d iytty-many'; $out = '/mnt/' + $at.Substring(0, 1).ToLower() + $at.Substring(2).Replace('\', '/')
}
"shell = $run`nconfirm-close = off`nupdates = off`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"; $env:APPDATA = $at; $bad = 0
function Check([bool]$ok, [string]$what) { if (-not $ok) { $script:bad++ }; Write-Host "$Shell, ${Panes}: $(if ($ok) { 'ok  ' } else { 'FAIL' }) $what" }
function Kids { @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($p.Id)") }
$name = $Shell; $before = @(Get-Process $name -ErrorAction SilentlyContinue).Id
function Mine { @(Get-Process $name -ErrorAction SilentlyContinue | Where-Object { $_.Id -notin $before }) }
$p = Start-Process $Exe -PassThru; $held = $p.Handle
try {
  foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $h = [Desk]::Find($p.Id); if ($h -ne [IntPtr]::Zero) { break } }
  [void][Desk]::SetWindowPos($h, [IntPtr]::Zero, 0, 0, 1000, 700, 0x14); [void][Desk]::SetForegroundWindow($h); Start-Sleep 3
  $clock = [Diagnostics.Stopwatch]::StartNew()
  foreach ($i in 2..$Panes) {
    $was = (Mine).Count
    if (($i - 1) % 4) { [Desk]::Press(0x12, 0x10, 0x44) } else { [Desk]::Press(0x11, 0x10, 0x54) }
    foreach ($j in 1..300) { if ((Mine).Count -gt $was) { break }; Start-Sleep -Milliseconds 50 }
  }
  $n = @(Kids).Count; Check ($n -eq $Panes) "$n shells after $([int]$clock.Elapsed.TotalSeconds) s"
  # The front one of each tab runs a command, once all of them are ready.
  Start-Sleep 20; $tabs = [Math]::Ceiling($Panes / 4)
  foreach ($t in 1..$tabs) {
    [Desk]::Press(0x11, 0x09); Start-Sleep -Milliseconds 150
    [Desk]::Type($h, $(if ($Shell -eq 'wsl') { "echo ok > '$out/t$t.ran'`r" } else { "'ok' > '$out\t$t.ran'`r" }))
  }
  foreach ($j in 1..60) { if ([IO.Directory]::GetFiles($at, '*.ran').Length -ge $tabs) { break }; Start-Sleep 1 }
  $n = [IO.Directory]::GetFiles($at, '*.ran').Length; Check ($n -eq $tabs) "$n of $tabs tabs ran their command"
  [Desk]::Press(0x11, 0x12, 0x39); Start-Sleep 1
  # What the tab shows that is in front now.
  Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes, WindowsBase
  $k = [Windows.Automation.TreeWalker]::ControlViewWalker; $c = $k.GetFirstChild([Windows.Automation.AutomationElement]::FromHandle($h))
  while ($c) { if ($c.Current.ClassName -eq 'TermControl') { Write-Host "$Shell, ${Panes}: a pane says: $($c.GetCurrentPattern([Windows.Automation.TextPattern]::Pattern).DocumentRange.GetText(300).Trim() -replace '\s+', ' ')" }; $c = $k.GetNextSibling($c) }
  $p.Refresh(); $o = Get-CimInstance Win32_OperatingSystem
  Write-Host ('{0}, {1}: iytty holds {2:0.0} MB, {3} handles; Windows has {4:0.0} of {5:0.0} GB free' -f $Shell, $Panes, ($p.PrivateMemorySize64 / 1MB), $p.HandleCount, ($o.FreePhysicalMemory / 1MB), ($o.TotalVisibleMemorySize / 1MB))
  $c0 = $p.TotalProcessorTime.TotalMilliseconds; Start-Sleep 10; $p.Refresh(); $idle = $p.TotalProcessorTime.TotalMilliseconds - $c0; Check ($idle -lt 500) ('a quiet window rests: {0:0} ms in 10 s' -f $idle)
  $clock.Restart(); [void]$p.CloseMainWindow(); $gone = $p.WaitForExit(60000)
  Check ($gone -and $p.ExitCode -eq 0) ('the window closed after {0:0.0} s' -f $clock.Elapsed.TotalSeconds)
  foreach ($j in 1..100) { if (-not (Mine)) { break }; Start-Sleep -Milliseconds 200 }; $n = @(Mine).Count; Check ($n -eq 0) "$n shells are left"
  Check (-not (Test-Path "$at\iytty\crash.txt")) 'no crash'
} finally {
  if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force }
  if ($Shell -eq 'wsl') { wsl.exe --unregister iytty-many | Out-Null }
}
if ($bad) { throw "$bad failed" }
