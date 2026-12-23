. "$PSScriptRoot\lib.ps1"
# Which program, run by iytty alone, is over and leaves the window open?
Add-Type @"
using System; using System.Runtime.InteropServices;
public static class Q { [DllImport("user32.dll")] public static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l); }
"@
$git = 'C:\Program Files\Git\usr\bin'; $none = "$env:TEMP\none"; New-Item -ItemType Directory -Force $none | Out-Null
$line = 'a line of a log that is as long as most of them are, with a number at its end '
[IO.File]::WriteAllText("$PWD\big.txt", ((1..50000 | ForEach-Object { "$line$_" }) -join "`r`n")); [IO.File]::WriteAllText("$PWD\small.txt", "one`r`ntwo")
$exe = @{ new = "$PWD\iytty_new.exe"; 'v0.8.0' = "$PWD\iytty_old.exe" }
$say = 0
foreach ($c in @(@('cat small', "`"$git\cat.exe`" small.txt"), @('git bash', '"C:\Program Files\Git\bin\bash.exe" --norc --noprofile -i -c "echo one"'), @('bash itself', "`"$git\bash.exe`" --norc --noprofile -i -c `"echo one`""), @('cmd cat big', "cmd.exe /c `"$git\cat.exe`" big.txt"))) {
  foreach ($v in 'new', 'v0.8.0') { $hung = 0; $n = if ($c[0] -like '*type*') { 4 } else { 10 }
    foreach ($i in 1..$n) { $q = [M]::Start($exe[$v], $c[1], $none, $null)
      if ($q.WaitForExit(5000)) { continue }; $hung++
      if ($say -lt 5) { $say++; $q.Refresh(); $t0 = $q.TotalProcessorTime.TotalMilliseconds; Start-Sleep 1; $q.Refresh()
        "typed hung ${v} $($c[0]) run ${i}: CPU $t0 then $($q.TotalProcessorTime.TotalMilliseconds), title '$($q.MainWindowTitle)', $($q.Threads.Count) threads"
        Get-CimInstance Win32_Process | Where-Object { $_.ParentProcessId -eq $q.Id -or $_.Name -match '^(cat|conhost)' } | ForEach-Object { $x = Get-Process -Id $_.ProcessId -ErrorAction SilentlyContinue; "typed   $($_.Name) $($_.ProcessId) parent $($_.ParentProcessId), CPU $($x.TotalProcessorTime.TotalMilliseconds), waits $(($x.Threads | ForEach-Object { $_.WaitReason }) -join ',')" }
        $script:h = [M]::Find($q.Id); if ($h -ne [IntPtr]::Zero) { [M]::SetForegroundWindow($h) | Out-Null; Shot "hung-$say"
          [Q]::PostMessageW($h, 0x102, [IntPtr]0x61, [IntPtr]1) | Out-Null; "typed   ended by a key: $($q.WaitForExit(1500))" } }
      if (-not $q.HasExited) { Get-CimInstance Win32_Process -Filter "ParentProcessId=$($q.Id)" | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }; "typed   over once its program is ended: $($q.WaitForExit(2000))"; if (-not $q.HasExited) { $q.Kill() } } }
    "typed $v $($c[0]): $hung of $n hung" } }
