# What the answers to screen readers cost: with nobody asking against the settings screen's build,
# and with somebody who asks for all of the text each time.
. "$PSScriptRoot\lib.ps1"
if (-not (Test-Path before)) { git worktree add -q before origin/feat/settings-screen }
$a = Start-Process iyi -ArgumentList 'build --release iytty.iyi -o ..\iytty_old.exe' -PassThru -NoNewWindow -WorkingDirectory before; $h_ = $a.Handle; $a.WaitForExit()
$exe = @{ old = "$PWD\iytty_old.exe"; new = "$PWD\iytty_new.exe" }; $which = 'old', 'new'
foreach ($w in $which) { "typed size, ${w}: $((Get-Item $exe[$w]).Length)" }
New-Item -ItemType Directory -Force "$env:TEMP\none" | Out-Null; $none = "$env:TEMP\none"
[IO.File]::WriteAllText("$env:TEMP\many.txt", ((1..10200 | ForEach-Object { "a line of a log that is as long as most of them are, with a number at its end $_" }) -join "`r`n") + "`r`n")
$t = @{}; foreach ($w in 'old', 'new', 'full', 'read') { $t[$w] = New-Object 'System.Collections.Generic.List[double]' }
foreach ($i in 1..40) { foreach ($w in $which) { $t[$w].Add([M]::Exit($exe[$w], $none)) } }
foreach ($w in $which) { "typed cmd /c exit, ${w}: $([M]::Say($t[$w]))"; $t[$w].Clear() }
foreach ($i in 1..4) { foreach ($w in $which) { [M]::Open($exe[$w], 'cmd.exe /k prompt $g$g$g$g$g', $none) | Out-Null; Start-Sleep 2; if ($i -eq 1) { "typed idle, ${w}: $([M]::Memory())" }; $t[$w].AddRange([M]::Keys(80)); if ($i -eq 1) { "typed after typing, ${w}: $([M]::Memory())" }; [M]::Kill() } }
foreach ($w in $which) { "typed a key to its letter, ${w}: $([M]::Say($t[$w]))" }
# A reader in a process of its own: at each change it asks for all of the text.
@'
param($id, $log)
$libs = 'UIAutomationClient', 'UIAutomationTypes', 'WindowsBase'; Add-Type -AssemblyName $libs
Add-Type -ReferencedAssemblies $libs -TypeDefinition @"
using System; using System.Collections.Generic; using System.Diagnostics; using System.Threading; using System.Windows.Automation;
public static class R { public static List<double> All = new List<double>(); static AutoResetEvent on = new AutoResetEvent(false); public static int Size;
  public static void Go(int id) { var w = AutomationElement.RootElement.FindFirst(TreeScope.Children, new PropertyCondition(AutomationElement.ProcessIdProperty, id)); var e = w.FindFirst(TreeScope.Children, new PropertyCondition(AutomationElement.ClassNameProperty, "TermControl"));
    var t = (TextPattern)e.GetCurrentPattern(TextPattern.Pattern); Automation.AddAutomationEventHandler(TextPattern.TextChangedEvent, w, TreeScope.Subtree, (s, a) => on.Set());
    new Thread(() => { while (true) { on.WaitOne(); var k = Stopwatch.StartNew(); Size = t.DocumentRange.GetText(-1).Length; lock (All) All.Add(k.Elapsed.TotalMilliseconds); } }) { IsBackground = true }.Start(); }
  public static string Say() { lock (All) { var a = All.ToArray(); Array.Sort(a); return a.Length == 0 ? "never" : a.Length + " times, " + Size + " letters, middle " + a[a.Length/2].ToString("0.0") + " ms, most " + a[a.Length-1].ToString("0.0") + " ms"; } } }
"@
[R]::Go($id); while ($true) { Start-Sleep -Milliseconds 500; [R]::Say() | Set-Content $log }
'@ | Out-File -Encoding ascii "$env:TEMP\asks.ps1"
foreach ($i in 1..3) { foreach ($w in 'full', 'read') {
  [M]::Open($exe.new, "cmd.exe /k `"type $env:TEMP\many.txt & prompt `$g`$g`$g`$g`$g`"", $none) | Out-Null; Start-Sleep 3
  if ($w -eq 'read') { $log = "$env:TEMP\asks$i.txt"; $q = Start-Process powershell -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File $env:TEMP\asks.ps1 $([M]::Last.Id) $log" -PassThru -WindowStyle Hidden; Start-Sleep 6 }
  $t[$w].AddRange([M]::Keys(80)); if ([M]::Why) { "typed $([M]::Why)"; [M]::Why = '' }
  if ($w -eq 'read') { Start-Sleep 1; "typed it asked $(Get-Content $log)"; "typed memory with a reader: $([M]::Memory())"; Stop-Process -Id $q.Id -Force } else { "typed memory, full history: $([M]::Memory())" }
  [M]::Kill() } }
"typed a key to its letter, 10,000 lines, nobody asks: $([M]::Say($t.full))"; "typed a key to its letter, 10,000 lines, a reader asks each time: $([M]::Say($t.read))"
exit 0
