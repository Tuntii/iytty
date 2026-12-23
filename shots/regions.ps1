# The private memory of an idle window, region by region, before and now.
. "$PSScriptRoot\lib.ps1"
Add-Type @'
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text; using System.Linq;
public class R {
  [StructLayout(LayoutKind.Sequential)] struct I { public IntPtr Base, Alloc; public uint P0; public ushort Part; public IntPtr Size; public uint State, Protect, Type; }
  [DllImport("kernel32.dll")] static extern IntPtr VirtualQueryEx(IntPtr p, IntPtr a, out I i, IntPtr n);
  public static string Of(IntPtr p) {
    var by = new Dictionary<long, long>(); var type = new Dictionary<string, long>(); long a = 0; I i;
    while (VirtualQueryEx(p, (IntPtr)a, out i, (IntPtr)Marshal.SizeOf(typeof(I))) != IntPtr.Zero) {
      long s = (long)i.Size;
      if (i.State == 0x1000) { string t = i.Type == 0x20000 ? "private" : i.Type == 0x40000 ? "mapped" : "image " + ((i.Protect & 0xCC) != 0 ? "written" : "read"); long o; type.TryGetValue(t, out o); type[t] = o + s; if (i.Type == 0x20000) { by.TryGetValue((long)i.Alloc, out o); by[(long)i.Alloc] = o + s; } }
      a = (long)i.Base + s; if (a <= 0 || a >= 0x7FFFFFFF0000) break;
    }
    return string.Join(", ", type.Select(x => x.Key + " " + x.Value / 1024 + " KB")) + " | " + string.Join(" ", by.Values.OrderByDescending(x => x).Where(x => x >= 32768).Select(x => (x / 1024).ToString()));
  }
}
'@
$new = "$PWD\iytty_new.exe"
if (-not (Test-Path base)) { git worktree add -q base v0.7.0 }; $a = Start-Process iyi -ArgumentList 'build --release iytty.iyi -o ..\iytty_old.exe' -PassThru -NoNewWindow -WorkingDirectory base; $h_ = $a.Handle; $a.WaitForExit()
$i = 0
foreach ($k in 1, 2) { foreach ($e in @('old', "$PWD\iytty_old.exe", ''), @('new', $new, ''), @('bare', $new, "title-bar = auto`nwindow-radius = 0`nheart = off")) {
  $i++; $d = "$env:TEMP\mem$i"; New-Item -ItemType Directory -Force "$d\iytty" | Out-Null; if ($e[2]) { [IO.File]::WriteAllText("$d\iytty\settings.txt", $e[2]) }
  [M]::Open($e[1], 'cmd.exe /k prompt $g$g$g$g$g', $d) | Out-Null; Start-Sleep 2
  $q = Get-Process | Where-Object { $_.Path -eq $e[1] } | Select-Object -First 1
  "typed $($e[0]): $([M]::Memory()) | $([R]::Of($q.Handle))"
  if ($k -eq 1) { "typed $($e[0]) modules $($q.Modules.Count): " + (($q.Modules | ForEach-Object ModuleName | Sort-Object) -join ' ') }
  [M]::Kill()
} }
