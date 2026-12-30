$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Threading;
public static class W {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h, int x, int y, int w, int hh, bool r);
  [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  public static void Type(IntPtr h, string s) { foreach (char c in s) { PostMessageW(h, 0x102, (IntPtr)c, (IntPtr)1); Thread.Sleep(5); } }
}
'@
$at = "$env:TEMP\probe"; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null; $env:APPDATA = $at
"confirm-close = off`nupdates = off`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"
Invoke-WebRequest https://github.com/Tuntii/iytty/releases/download/v0.27.0/iytty.exe -OutFile "$at\iytty.exe"
$env:HOME = $at
(1..200 | ForEach-Object { "file line $_" }) | Out-File -Encoding ascii "$at\f.txt"
$git = 'C:\Program Files\Git\usr\bin'; $env:PATH = "$env:PATH;$git"
function Run($line) {
  $script:p = Start-Process "$at\iytty.exe" -ArgumentList $line -WorkingDirectory $at -PassThru
  foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $p.Refresh(); if ($p.MainWindowHandle -ne [IntPtr]::Zero) { break } }
  $script:h = $p.MainWindowHandle; [void][W]::SetForegroundWindow($h); [void][W]::MoveWindow($h, 20, 20, 900, 600, $true); Start-Sleep 5
  $c = New-Object Windows.Automation.PropertyCondition ([Windows.Automation.AutomationElement]::ClassNameProperty), 'TermControl'
  $script:t = [Windows.Automation.AutomationElement]::FromHandle($h).FindFirst('Children', $c).GetCurrentPattern([Windows.Automation.TextPattern]::Pattern)
}
function Show($what) { "---- $what"; ($t.DocumentRange.GetText(-1) -split "`n" | ForEach-Object { $_.TrimEnd() } | Where-Object { $_ }) -join "`n" }
function Say($s, $wait = 2) { [W]::Type($h, $s); Start-Sleep $wait }
foreach ($shell in 'cmd.exe /k "prompt $g$s"', 'powershell.exe -NoLogo -NoProfile', '"C:\Program Files\Git\bin\bash.exe" --norc -i') {
  "======== $shell"; Run $shell
  $long = 'W' * 150
  Say "echo MARK1 $long`r"; Say "echo MARK2`r"
  Say "vim --clean f.txt`r" 3; Show 'in vim'
  [void][W]::MoveWindow($h, 20, 20, 500, 400, $true); Start-Sleep 2; Show 'vim, smaller'
  [void][W]::MoveWindow($h, 20, 20, 1000, 650, $true); Start-Sleep 2
  Say ":q`r" 3; Say "echo AFTER1`r"; Show 'after vim quit, resized inside'
  Say "vim --clean f.txt`r" 3; [void][W]::MoveWindow($h, 20, 20, 500, 400, $true); Start-Sleep 1
  Get-Process vim | Stop-Process -Force; Start-Sleep 3; Say "echo AFTER2`r"; Show 'after vim killed'
  Say "less f.txt`r" 3; Say " " 1; Show 'less page 2'; Say "q" 2; Say "echo AFTER3`r"; Show 'after less'
  Say "less f.txt`r" 3; Get-Process less | Stop-Process -Force; Start-Sleep 3; Say "echo AFTER4`r"; Show 'after less killed'
  Stop-Process -Id $p.Id -Force
}
