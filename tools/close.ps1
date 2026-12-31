# Does iytty end as it should when its window is closed while it has the keyboard, also when the
# program in it takes its time to end?
# It takes the keyboard: for GitHub's machines (ci.yml).
param([string]$Exe = "$PWD\iytty.exe")
$ErrorActionPreference = 'Stop'
Add-Type @'
using System; using System.Runtime.InteropServices;
public static class Win {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
}
'@
# A program that takes a second and a half to end, as some shells do.
$slow = "$env:TEMP\slow_to_end.exe"; Remove-Item $slow -ErrorAction SilentlyContinue
Add-Type -OutputType ConsoleApplication -OutputAssembly $slow -TypeDefinition @'
using System; using System.Runtime.InteropServices; using System.Threading;
public static class Slow {
  delegate bool Told(int what);
  [DllImport("kernel32.dll")] static extern bool SetConsoleCtrlHandler(Told f, bool add);
  static Told told = what => { Thread.Sleep(1500); return false; };
  static void Main() { SetConsoleCtrlHandler(told, true); Console.WriteLine("ready"); Thread.Sleep(Timeout.Infinite); }
}
'@
$at = "$env:TEMP\iytty_close"; $env:APPDATA = $at; $bad = 0
foreach ($what in 'cmd.exe /k', $slow) {
  foreach ($i in 1..3) {
    Remove-Item $at -Recurse -Force -ErrorAction SilentlyContinue; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null
    # Else it would ask whether to close.
    'confirm-close = off' | Out-File -Encoding ascii "$at\iytty\settings.txt"
    $p = Start-Process $Exe -ArgumentList $what -PassThru; $held = $p.Handle
    try {
      foreach ($j in 1..100) { Start-Sleep -Milliseconds 100; $p.Refresh(); if ($p.MainWindowHandle -ne [IntPtr]::Zero) { break } }
      $h = $p.MainWindowHandle; Start-Sleep 3; [void][Win]::SetForegroundWindow($h); Start-Sleep -Milliseconds 300
      $front = [Win]::GetForegroundWindow() -eq $h
      [void]$p.CloseMainWindow(); $ended = $p.WaitForExit(15000)
      $crash = Get-ChildItem $at -Recurse -Filter crash.txt | ForEach-Object { Get-Content $_.FullName -Raw }
      if ($front -and $ended -and $p.ExitCode -eq 0 -and -not $crash) { "ok   $what" }
      else { $bad++; "FAIL ${what}: in front $front, ended $ended$(if ($ended) { ' with ' + $p.ExitCode }) $crash" }
    } finally { if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
  }
}
# A shell starts in the folder of the settings, however its slashes lean.
$own = "$env:USERPROFILE\iytty_start"; New-Item -ItemType Directory -Force $own, "$at\iytty" | Out-Null
foreach ($folder in '~\iytty_start', '~/iytty_start') {
  Remove-Item "$at\cd.txt" -ErrorAction SilentlyContinue
  "confirm-close = off`nupdates = off`nstart-folder = $folder`nshell = cmd.exe /c cd > `"$at\cd.txt`"" | Out-File -Encoding ascii "$at\iytty\settings.txt"
  $p = Start-Process $Exe -PassThru; $held = $p.Handle
  if (-not $p.WaitForExit(15000)) { Stop-Process -Id $p.Id -Force }
  $in = "$(Get-Content "$at\cd.txt" -ErrorAction SilentlyContinue)".Trim()
  if ($in -eq $own) { "ok   start-folder = $folder" } else { $bad++; "FAIL start-folder = ${folder}: in $in" }
}
if ($bad) { throw "$bad failed" }
