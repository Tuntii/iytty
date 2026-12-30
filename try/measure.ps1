param([string[]]$Exe, [int]$Rounds = 10)
$ErrorActionPreference = 'Stop'
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Diagnostics; using System.Collections.Generic; using System.Text;
public static class M {
  delegate bool En(IntPtr h, IntPtr l);
  [DllImport("user32")] static extern bool EnumWindows(En f, IntPtr l);
  [DllImport("user32")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("psapi")] static extern bool QueryWorkingSet(IntPtr p, IntPtr[] v, int cb);
  [StructLayout(LayoutKind.Sequential)] public struct MBI { public IntPtr Base, Alloc; public uint AllocProtect; public ushort Partition; public IntPtr Size; public uint State, Protect, Type; }
  [DllImport("kernel32")] static extern IntPtr VirtualQueryEx(IntPtr p, IntPtr a, out MBI m, IntPtr n);
  [DllImport("kernel32")] static extern bool ReadProcessMemory(IntPtr p, IntPtr a, byte[] b, IntPtr n, out IntPtr got);
  public static double Seen(int pid, Stopwatch w) {
    while (w.Elapsed.TotalSeconds < 20) {
      bool yes = false;
      EnumWindows((h, l) => { uint p; GetWindowThreadProcessId(h, out p); if (p == pid && IsWindowVisible(h)) { yes = true; return false; } return true; }, IntPtr.Zero);
      if (yes) return w.Elapsed.TotalMilliseconds;
    }
    return -1;
  }
  public static HashSet<long> Pages(Process p) {
    var v = new IntPtr[1 << 20];
    if (!QueryWorkingSet(p.Handle, v, v.Length * 8)) throw new Exception("QueryWorkingSet");
    var s = new HashSet<long>();
    for (long i = 1; i <= (long)v[0]; i++) { long e = (long)v[i]; if ((e & 0x100) == 0) s.Add(e >> 12); }
    return s;
  }
  // Committed private memory, by reservation: the large ones one by one.
  public static string Map(Process p) {
    var ws = Pages(p); long a = 0; MBI m;
    var by = new SortedDictionary<long, long[]>();
    while (VirtualQueryEx(p.Handle, (IntPtr)a, out m, (IntPtr)Marshal.SizeOf(typeof(MBI))) != IntPtr.Zero) {
      long b = (long)m.Base, n = (long)m.Size;
      if (m.State == 0x1000 && (m.Type == 0x20000 || (m.Protect & 0xCC) != 0)) {
        long key = (long)m.Alloc; long[] r;
        if (!by.TryGetValue(key, out r)) by[key] = r = new long[3];
        r[0] += n; r[2] = m.Type;
        for (long x = b; x < b + n; x += 4096) if (ws.Contains(x >> 12)) r[1] += 4096;
      }
      a = b + n;
    }
    var o = new StringBuilder(); long sc = 0, sr = 0, rest = 0, restr = 0, ar = 0, arc = 0, arr = 0;
    foreach (var kv in by) {
      long c = kv.Value[0], r = kv.Value[1]; sc += c; sr += r;
      string what = kv.Value[2] == 0x20000 ? "private" : kv.Value[2] == 0x1000000 ? "image, written" : "mapped";
      var head = new byte[8]; IntPtr got;
      if (kv.Value[2] == 0x20000 && (kv.Key & 0xFFFFFF) == 0 && ReadProcessMemory(p.Handle, (IntPtr)(kv.Key + 1736), head, (IntPtr)8, out got)) {
        long chunk = BitConverter.ToInt64(head, 0);
        if (chunk >= 16 && chunk <= 1 << 20) { ar++; arc += c; arr += r; what = "arena of " + chunk + " B chunks"; }
      }
      if (c >= 200 * 1024 || what.StartsWith("arena")) o.AppendLine(string.Format("MAP {0,7} KB committed {1,6} KB in RAM  {2}", c / 1024, r / 1024, what));
      else { rest += c; restr += r; }
    }
    o.AppendLine(string.Format("MAP {0} arenas: {1} KB committed, {2} KB in RAM", ar, arc / 1024, arr / 1024));
    o.AppendLine(string.Format("MAP smaller ones: {0} KB, {1} KB in RAM", rest / 1024, restr / 1024));
    o.AppendLine(string.Format("MAP all: {0} KB committed, {1} KB in RAM", sc / 1024, sr / 1024));
    return o.ToString();
  }
}
'@
function Measure-One($path, [switch]$map) {
  $w = [Diagnostics.Stopwatch]::StartNew()
  $p = Start-Process $path -ArgumentList 'cmd.exe' -PassThru
  $seen = [M]::Seen($p.Id, $w)
  Start-Sleep 3
  $p.Refresh()
  $r = [pscustomobject]@{ seen = $seen; bytes = $p.PrivateMemorySize64 / 1MB; ws = [M]::Pages($p).Count * 4 / 1024 }
  if ($map) { $text = [M]::Map($p) }
  taskkill /T /F /PID $p.Id | Out-Null
  $p.WaitForExit()
  Start-Sleep 1
  if ($map) { "== $path"; $text }
  $r
}
foreach ($e in $Exe) { $null = Measure-One $e }
$all = @{}
foreach ($i in 1..$Rounds) {
  $order = @($Exe); if ($i % 2 -eq 0) { [array]::Reverse($order) }
  foreach ($e in $order) {
    $r = Measure-One $e
    $n = (Get-Item $e).BaseName
    'RUN {0} {1}: seen {2:N0} ms, private bytes {3:N2} MB, private working set {4:N2} MB' -f $n, $i, $r.seen, $r.bytes, $r.ws
    $all[$n] += , $r
  }
}
foreach ($n in $all.Keys | Sort-Object) {
  $s = foreach ($k in 'seen', 'bytes', 'ws') { $v = @($all[$n] | ForEach-Object { $_.$k } | Sort-Object); '{0} median {1:N2} ({2:N2}..{3:N2})' -f $k, $v[[int](($v.Count - 1) / 2)], $v[0], $v[-1] }
  "SUM $n | " + ($s -join ' | ')
}
foreach ($e in $Exe | Where-Object { $_ -notmatch 'before' }) { Measure-One $e -map | Where-Object { $_ -is [string] } }
