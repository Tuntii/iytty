# Not to be merged. So many panes in one real window, a program of its own in each: does the limit
# hold, does each get its keys, is none left out when all write, and what is left when all end at
# once (use), or when the window is closed over them (close). It takes the keyboard.
param([string]$Exe, [int]$Panes = 100, [switch]$Limit, [ValidateSet('use', 'close')][string]$Mode = 'use', [string]$Name = 'iytty', [string]$Picture)
$ErrorActionPreference = 'Stop'
Add-Type ([regex]::Match((Get-Content "$PSScriptRoot\long.ps1" -Raw), "(?s)Add-Type @'\r?\n(.*?)\r?\n'@").Groups[1].Value)
$at = "$env:TEMP\iytty-hundred"; Remove-Item $at -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force "$at\iytty" | Out-Null
Add-Type -OutputType ConsoleApplication -OutputAssembly "$at\pane.exe" -TypeDefinition @'
using System; using System.Diagnostics; using System.IO; using System.Reflection; using System.Threading;
public static class PaneProgram {
  static void Main() {
    var me = Path.Combine(Path.GetDirectoryName(Assembly.GetExecutingAssembly().Location), Process.GetCurrentProcess().Id.ToString());
    var flood = EventWaitHandle.OpenExisting("iytty-flood"); var still = EventWaitHandle.OpenExisting("iytty-still"); var end = EventWaitHandle.OpenExisting("iytty-end");
    Console.WriteLine("ready"); File.WriteAllText(me + ".here", "");
    var t = new Thread(() => { string l; while ((l = Console.ReadLine()) != null) File.AppendAllText(me + ".typed", l + "\n"); }); t.IsBackground = true; t.Start();
    if (WaitHandle.WaitAny(new WaitHandle[] { flood, end }) == 1) return;
    int n = 0; while (!still.WaitOne(0)) { n++; Console.WriteLine("line " + n + " of a program that does not stop writing"); }
    Console.WriteLine("last " + n); File.WriteAllText(me + ".done", n.ToString());
    end.WaitOne();
  }
}
'@
$flood, $still, $end = 'flood', 'still', 'end' | ForEach-Object { New-Object Threading.EventWaitHandle $false, 'ManualReset', "iytty-$_" }
"shell = $at\pane.exe`nconfirm-close = off`nupdates = off`ncursor-color = #ff00ff`ncursor-blink = off`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"
$env:APPDATA = $at; $bad = New-Object Collections.Generic.List[string]
function Say([string]$s) { Write-Host "$Name, ${Panes}: $s" }
function Check([bool]$ok, [string]$what) { if ($ok) { Say "ok   $what" } else { Say "FAIL $what"; $bad.Add($what) } }
function Files([string]$kind) { [IO.Directory]::GetFiles($at, "*.$kind").Length }
# Until it is so, or that many seconds; how long it took, in ms.
function Until([scriptblock]$so, [double]$s) { $c = [Diagnostics.Stopwatch]::StartNew(); while (-not (& $so)) { if ($c.Elapsed.TotalSeconds -gt $s) { return -1 }; Start-Sleep -Milliseconds 20 }; [int]$c.ElapsedMilliseconds }
function Kids { @(Get-CimInstance Win32_Process -Filter "ParentProcessId=$($p.Id)") }
function Holds([string]$when) { $p.Refresh(); $script:handles = $p.HandleCount; Say ('{0}: {1:0.0} MB own, {2:0.0} in RAM, {3} handles, {4} GDI' -f $when, ($p.PrivateMemorySize64 / 1MB), ($p.WorkingSet64 / 1MB), $p.HandleCount, [Desk]::GetGuiResources($p.Handle, 0)) }
function Key-Time([string]$when) { try { $k = [Desk]::Keys($h, 60); Say ('key to letter, {0}: middle {1:0.00}, 95% under {2:0.00}, most {3:0.00} ms' -f $when, $k[30], $k[56], $k[59]) } catch { Check $false "keys, ${when}: $($_.Exception.InnerException.Message)" } }
function New-Tab { [Desk]::Press(0x11, 0x10, 0x54) }
function New-Pane { [Desk]::Press(0x12, 0x10, 0x44) }

$p = Start-Process $Exe -ArgumentList 'cmd.exe /k prompt $g' -PassThru; $held = $p.Handle
try {
  foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $h = [Desk]::Find($p.Id); if ($h -ne [IntPtr]::Zero) { break } }
  [void][Desk]::SetWindowPos($h, [IntPtr]::Zero, 0, 0, 1000, 700, 0x14); [void][Desk]::SetForegroundWindow($h); Start-Sleep 2
  Holds 'one pane'; $first = $handles
  # Four in each tab.
  $slowest = 0; $clock = [Diagnostics.Stopwatch]::StartNew()
  foreach ($i in 2..$Panes) {
    if (($i - 1) % 4) { New-Pane } else { New-Tab }
    $ms = Until { (Files 'here') -ge $i - 1 } 15
    if ($ms -lt 0) { Check $false "pane $i did not open"; throw 'no use to go on' }
    $slowest = [Math]::Max($slowest, $ms)
  }
  Say "opened in $([int]$clock.Elapsed.TotalSeconds) s, the slowest after $slowest ms"
  $k = @(Kids); Check ($k.Count -eq $Panes) "$($k.Count) programs run: $(($k | Group-Object Name | ForEach-Object { "$($_.Count) $($_.Name)" }) -join ', ')"
  if ($Mode -eq 'close') {
    Holds 'all open'; $clock.Restart(); [void][Desk]::SetForegroundWindow($h); [void]$p.CloseMainWindow()
    $gone = $p.WaitForExit(60000); $s = $clock.Elapsed.TotalSeconds
    Check ($gone -and $p.ExitCode -eq 0) ('the window closed after {0:0.0} s with {1}' -f $s, $(if ($gone) { $p.ExitCode } else { 'nothing' }))
    [void](Until { -not (Get-Process pane -ErrorAction SilentlyContinue) } 10); $left = @(Get-Process pane -ErrorAction SilentlyContinue).Count
    Check ($left -eq 0) "$left programs are left"
  } else {
    if ($Limit) {
      New-Tab; Start-Sleep 2; New-Pane; Start-Sleep 2
      $n = @(Kids).Count; Check ($n -eq $Panes) "no more than $Panes open: $n"
    }
    # The one in front of each tab gets what is typed there.
    $tabs = [Math]::Ceiling($Panes / 4); $slowest = 0
    foreach ($t in 1..$tabs) {
      [Desk]::Press(0x11, 0x09); Start-Sleep -Milliseconds 100; [Desk]::Type($h, "hi`r")
      $ms = Until { (Files 'typed') -ge $t } 10; if ($ms -lt 0) { Check $false "tab $t of $tabs got no keys"; break }; $slowest = [Math]::Max($slowest, $ms)
    }
    $n = Files 'typed'; Check ($n -eq $tabs) "$n of $tabs tabs got their keys, the slowest after $slowest ms"
    # The shell at the left of the first tab.
    [Desk]::Press(0x11, 0x12, 0x31); Start-Sleep -Milliseconds 300; [Desk]::Press(0x12, 0x25); Start-Sleep -Milliseconds 100; [Desk]::Press(0x12, 0x25); Start-Sleep 1
    Holds 'all open'
    $p.Refresh(); $c0 = $p.TotalProcessorTime.TotalMilliseconds; Start-Sleep 10; $p.Refresh()
    $idle = $p.TotalProcessorTime.TotalMilliseconds - $c0; Say ('CPU while all is quiet: {0:0} ms in 10 s' -f $idle)
    Check ($idle -lt 500) 'a quiet window rests'
    Key-Time 'all quiet'
    if ($Picture) {
      Add-Type -AssemblyName System.Drawing; $b = New-Object Drawing.Bitmap 1000, 700; $g = [Drawing.Graphics]::FromImage($b)
      $g.CopyFromScreen(0, 0, 0, 0, $b.Size); $b.Save($Picture); $g.Dispose(); $b.Dispose()
    }
    $clock.Restart(); [void]$flood.Set(); Start-Sleep 3; Key-Time 'all write'
    $rest = 20 - $clock.Elapsed.TotalSeconds; if ($rest -gt 0) { Start-Sleep $rest }
    [void]$still.Set(); $ms = Until { (Files 'done') -ge $Panes - 1 } 60
    $lines = @([IO.Directory]::GetFiles($at, '*.done') | ForEach-Object { [int][IO.File]::ReadAllText($_) } | Sort-Object)
    Check ($lines.Count -eq $Panes - 1 -and $lines[0] -gt 0) "$($lines.Count) of $($Panes - 1) wrote, $($lines[0]) to $($lines[-1]) lines, $(($lines | Measure-Object -Sum).Sum) in all, still after $ms ms"
    Start-Sleep 1; Holds 'after the writing'
    $clock.Restart(); [void]$end.Set(); $ms = Until { -not (Get-Process pane -ErrorAction SilentlyContinue) } 60
    Check ($ms -ge 0) "all others ended at once, gone after $ms ms"
    Start-Sleep 2; $n = @(Kids).Count; Check ($n -eq 1) "$n program is left"
    [Desk]::Type($h, "echo it lives> `"$at\lives.txt`"`r"); $ms = Until { Test-Path "$at\lives.txt" } 10; Check ($ms -ge 0) 'the first shell goes on'
    Holds 'one pane again'; Check ($handles -lt $first + 40) "handles are given back: $first, now $handles"
    # There is room again.
    $flood, $still, $end | ForEach-Object { [void]$_.Reset() }; Remove-Item "$at\*.here"
    New-Tab; [void](Until { (Files 'here') -ge 1 } 10); New-Pane; [void](Until { (Files 'here') -ge 2 } 10); Check ((Files 'here') -eq 2) 'two more open afterwards'
    [void]$p.CloseMainWindow(); $gone = $p.WaitForExit(20000); Check ($gone -and $p.ExitCode -eq 0) 'the window closes'
  }
  Check (-not (Test-Path "$at\iytty\crash.txt")) "no crash $(Get-Content "$at\iytty\crash.txt" -Raw -ErrorAction SilentlyContinue)"
} catch {
  $bad.Add("$_"); Say "FAIL $_"; Get-Content "$at\iytty\crash.txt" -ErrorAction SilentlyContinue
} finally {
  if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force }
  Get-Process pane -ErrorAction SilentlyContinue | Stop-Process -Force
  $flood, $still, $end | ForEach-Object { $_.Dispose() }
}
if ($bad) { throw "$Name, ${Panes}: $($bad.Count) failed" }
