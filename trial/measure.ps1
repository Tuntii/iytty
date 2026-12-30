param([string]$Exe, [string]$After, [string]$Flood)
$builds = @{ before = $Exe; after = $After }
$ErrorActionPreference = 'Stop'
Add-Type @'
using System; using System.Collections.Generic; using System.Diagnostics; using System.Runtime.InteropServices; using System.Threading;
public static class Desk {
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowExW(IntPtr p, IntPtr after, string c, string t);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int hh, uint f);
  [DllImport("user32.dll")] static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);
  [DllImport("user32.dll")] static extern IntPtr SendMessageTimeoutW(IntPtr h, uint m, IntPtr w, IntPtr l, uint f, uint t, out IntPtr r);
  public static IntPtr Find(int pid) { var h = IntPtr.Zero; while ((h = FindWindowExW(IntPtr.Zero, h, "iytty", null)) != IntPtr.Zero) { uint p; GetWindowThreadProcessId(h, out p); if (p == pid && IsWindowVisible(h)) break; } return h; }
  public static void Press(params byte[] keys) { foreach (var k in keys) { keybd_event(k, 0, 0, UIntPtr.Zero); Thread.Sleep(15); } Array.Reverse(keys); foreach (var k in keys) { keybd_event(k, 0, 2, UIntPtr.Zero); Thread.Sleep(15); } }
  // How long the window takes to answer, asked again and again.
  public static string Ask(IntPtr h, int ms) {
    var all = new List<double>(); var clock = Stopwatch.StartNew(); IntPtr r;
    while (clock.ElapsedMilliseconds < ms) { var s = Stopwatch.StartNew(); SendMessageTimeoutW(h, 0, IntPtr.Zero, IntPtr.Zero, 0, 10000, out r); all.Add(s.Elapsed.TotalMilliseconds); Thread.Sleep(3); }
    all.Sort(); int n = all.Count;
    return string.Format("n {0}, middle {1:0.00}, 99% {2:0.00}, longest {3:0.0} ms, over 16 ms: {4}, over 50 ms: {5}", n, all[n / 2], all[n * 99 / 100], all[n - 1], all.FindAll(x => x > 16).Count, all.FindAll(x => x > 50).Count);
  }
}
'@
function Run([string]$build, [int]$panes, [int]$chunk, [string]$text, [int]$rep) {
  $Exe = $builds[$build]
  $at = "$env:TEMP\m-$build-$panes-$chunk-$text-$rep"
  New-Item -ItemType Directory -Force "$at\iytty" | Out-Null
  "shell = `"$Flood`"`ncursor-blink = off`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"
  $env:APPDATA = $at; $env:FLOOD_DIR = $at; $env:FLOOD_CHUNK = "$chunk"; $env:FLOOD_SECS = '8'; $env:FLOOD_TEXT = $text
  $p = Start-Process $Exe -ArgumentList "`"$Flood`"" -PassThru
  foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $h = [Desk]::Find($p.Id); if ($h -ne [IntPtr]::Zero) { break } }
  [void][Desk]::SetWindowPos($h, [IntPtr]::Zero, 0, 0, 1020, 720, 0x14); [void][Desk]::SetForegroundWindow($h); Start-Sleep 1
  if ($panes -ge 2) { [Desk]::Press(0x12, 0x10, 0xBB); Start-Sleep 1 }
  if ($panes -ge 4) { [Desk]::Press(0x12, 0x10, 0xBD); Start-Sleep 1; [Desk]::Press(0x12, 0x25); Start-Sleep -Milliseconds 300; [Desk]::Press(0x12, 0x10, 0xBD); Start-Sleep 1 }
  foreach ($i in 1..100) { if (@(Get-ChildItem "$at\*.ready").Count -ge $panes) { break }; Start-Sleep -Milliseconds 100 }
  $ready = @(Get-ChildItem "$at\*.ready").Count
  $idle = [Desk]::Ask($h, 1000)
  New-Item -ItemType File "$at\go" | Out-Null
  Start-Sleep -Milliseconds 500
  $busy = [Desk]::Ask($h, 7000)
  foreach ($i in 1..300) { if (@(Get-ChildItem "$at\*.out").Count -ge $ready) { break }; Start-Sleep -Milliseconds 100 }
  $rates = Get-ChildItem "$at\*.out" | Sort-Object Name | ForEach-Object { $b, $ms = (Get-Content $_) -split ' '; [Math]::Round([double]$b / [double]$ms / 1000, 2) }
  New-Item -ItemType File "$at\quit" | Out-Null
  $p.Refresh(); $cpu = [Math]::Round($p.TotalProcessorTime.TotalSeconds, 1)
  Stop-Process -Id $p.Id -Force; Start-Sleep 1
  "RES | $build | panes $ready | chunk $chunk | $text | rep $rep | idle: $idle"
  "RES | $build | panes $ready | chunk $chunk | $text | rep $rep | busy: $busy"
  "RES | $build | panes $ready | chunk $chunk | $text | rep $rep | MB/s each: $($rates -join ' ') total $([Math]::Round(($rates | Measure-Object -Sum).Sum, 2)) | iytty CPU $cpu s"
}
foreach ($rep in 1..3) {
  foreach ($panes in 1, 4) { foreach ($build in 'before', 'after') { Run $build $panes 4096 'log' $rep } }
  foreach ($build in 'before', 'after') { Run $build 1 65536 'log' $rep }
}
