param([string]$what = 'term', [string]$how = 'real')
. "$PSScriptRoot\lib.ps1"
# A window whose scale changes has to look, to the pixel, as one that was opened at that scale.
Add-Type -ReferencedAssemblies System.Drawing @'
using System; using System.Collections.Generic; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices;
public static class D {
  [DllImport("kernel32.dll")] static extern IntPtr OpenProcess(uint a, bool i, int pid);
  [DllImport("kernel32.dll")] static extern IntPtr VirtualAllocEx(IntPtr p, IntPtr at, IntPtr n, uint t, uint f);
  [DllImport("kernel32.dll")] static extern bool WriteProcessMemory(IntPtr p, IntPtr at, int[] b, IntPtr n, IntPtr z);
  [DllImport("user32.dll")] static extern IntPtr SendMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string d, int n, byte[] m);
  [DllImport("user32.dll")] static extern int GetDisplayConfigBufferSizes(uint f, out int p, out int m);
  [DllImport("user32.dll")] static extern int QueryDisplayConfig(uint f, ref int p, byte[] ps, ref int m, byte[] ms, IntPtr t);
  [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(int[] h);
  // As Windows does when the window comes to a display of another scale, with the place it proposes.
  public static void Send(IntPtr h, int pid, int dpi, int l, int t, int r, int b) { var p=OpenProcess(0x38,false,pid); var at=VirtualAllocEx(p,IntPtr.Zero,(IntPtr)4096,0x3000,4); WriteProcessMemory(p,at,new[]{l,t,r,b},(IntPtr)16,IntPtr.Zero); SendMessageW(h,0x2E0,(IntPtr)(dpi|dpi<<16),at); }
  public static string Modes() { var m=new byte[220]; m[68]=220; var s=new SortedSet<string>(); for (int i=0; EnumDisplaySettingsW(null,i,m); i++) s.Add(BitConverter.ToInt32(m,172)+"x"+BitConverter.ToInt32(m,176)); return string.Join(" ",s); }
  public static string Scales() { int p,m; GetDisplayConfigBufferSizes(2,out p,out m); var ps=new byte[72*p]; var ms=new byte[64*m]; QueryDisplayConfig(2,ref p,ps,ref m,ms,IntPtr.Zero); var g=new int[]{-3,32,BitConverter.ToInt32(ps,0),BitConverter.ToInt32(ps,4),BitConverter.ToInt32(ps,8),0,0,0}; int e=DisplayConfigGetDeviceInfo(g); return "answer "+e+": least "+g[5]+", now "+g[6]+", most "+g[7]; }
  public static Bitmap Take(int x, int y, int w, int h) { var b=new Bitmap(w,h,PixelFormat.Format32bppRgb); using (var g=Graphics.FromImage(b)) g.CopyFromScreen(x,y,0,0,b.Size); return b; }
  static int[] Bits(Bitmap b) { var d=b.LockBits(new Rectangle(0,0,b.Width,b.Height),ImageLockMode.ReadOnly,PixelFormat.Format32bppRgb); var a=new int[b.Width*b.Height]; Marshal.Copy(d.Scan0,a,0,a.Length); b.UnlockBits(d); return a; }
  // How many pixels differ, and the box around them.
  public static string Diff(Bitmap a, Bitmap b) { if (a.Size!=b.Size) return "sizes "+a.Size+" "+b.Size; var x=Bits(a); var y=Bits(b); int n=0,l=99999,t=99999,r=0,o=0; for (int i=0;i<x.Length;i++) if (((x[i]^y[i])&0xFFFFFF)!=0) { n++; int px=i%a.Width, py=i/a.Width; l=Math.Min(l,px); t=Math.Min(t,py); r=Math.Max(r,px); o=Math.Max(o,py); } return n==0?"same":n+" pixels in "+l+","+t+" to "+r+","+o; }
}
'@
"modes $([D]::Modes())"; foreach ($m in @(3840, 2160), @(2560, 1600), @(2560, 1440)) { $s = [M]::Mode($m[0], $m[1]); $s; if ($s -match ': 0$') { break } }
Rest 1500; "scales $([D]::Scales())"
$screen = [Windows.Forms.Screen]::PrimaryScreen.Bounds; "screen $screen"
$set = "cursor-blink = off`ncursor-color = #ff00ff`nshell = cmd.exe /k `"prompt `$g`$s`"`nwindow-radius = 0`n"
function Say-It([string]$s, [int]$ms = 500) { [M]::Type($h, $s); [M]::Press(0x0D); Rest $ms }
function Fill([string]$name) { Say-It "type C:\src\text.txt"; if ($name) { Say-It "title $name" } }
New-Item -ItemType Directory -Force C:\src | Out-Null; $e = [string][char]27
[IO.File]::WriteAllText('C:\src\text.txt', "$e[32mgreen$e[0m $e[4munder$e[0m $e[7minverse$e[0m`r`n+--------+  a box`r`n|  $e[31mred$e[0m   |`r`n+--------+`r`n1234567890 the quick brown fox jumps over the lazy dog`r`n")
function Build([string]$name) {
  Open-It 'cmd.exe /k "prompt $g$s"' $set 'C:\src'
  if ($name -ne 'page') { Fill 'one' }
  if ($name -eq 'panes') { [M]::Press(0x11, 0x10, 0x54); Rest 900; Fill 'two'; [M]::Press(0x12, 0x10, 0xBB); Rest 900; Fill 'three'; [M]::Press(0x12, 0x10, 0xBD); Rest 900; Fill 'four' }
  if ($name -eq 'find') { [M]::Press(0x11, 0x10, 0x46); Rest 300; [M]::Type($h, 'the'); Rest 500 }
  if ($name -eq 'page') { [M]::Press(0x11, 0xBC); Rest 900; [M]::Press(0x28); [M]::Press(0x28); Rest 200 }
  [M]::SetCursorPos($screen.Right - 3, 3) | Out-Null; Rest 300
}
function Rect { $r = New-Object M+R; [M]::GetWindowRect($h, [ref]$r) | Out-Null; $r }
function Picture { $r = Rect; [D]::Take($r.L, $r.T, $r.Ri - $r.L, $r.B - $r.T) }
$k0 = 1.0
function Change([int]$to) {
  if ($how -eq 'real') { $s = [M]::Scale($to); if ($s -notmatch ': 0$') { $s } ; Rest 1500 } else {
    $r = Rect; $f = $to / 100 / $script:k0; $script:k0 = $to / 100; $l = if ($r.L -gt 100) { 40 } else { 140 }
    [D]::Send($h, $p.Id, 96 * $to / 100, $l, 30, $l + [Math]::Round(($r.Ri - $r.L) * $f), 30 + [Math]::Round(($r.B - $r.T) * $f)); Rest 700 }
}
if ($how -eq 'real') { Change 100 }
Build $what; $first = Rect; $w0 = $first.Ri - $first.L; $h0 = $first.B - $first.T; "typed $what at 100: $w0 x $h0"
[M]::SetWindowPos($h, [IntPtr]::Zero, 40, 30, 0, 0, 0x15) | Out-Null
$mine = @{ p = $p; h = $h; data = $data }; $n = 0
foreach ($to in 125, 150, 175, 200, 175, 150, 125, 100, 200, 100, 150, 100) {
  $n++; $h = $mine.h; $p = $mine.p; [M]::SetForegroundWindow($h) | Out-Null
  Change $to; if ($p.HasExited) { "FAIL gone at $to`: $($p.ExitCode)"; exit 1 }
  $r = Rect; $size = "$($r.Ri - $r.L)x$($r.B - $r.T)"; $a = Picture; $a.Save("$out\$what-$('{0:00}' -f $n)-$to.png"); $dpi = [M]::GetDpiForWindow($h)
  if ($to -eq 100) { Check "$what step $n, as large as at first" $size "$($w0)x$h0" }
  if ($how -ne 'real') { "typed $what step $n, $to`: $size"; continue }
  [M]::SetWindowPos($h, [IntPtr]::Zero, -5000, 30, 0, 0, 0x15) | Out-Null
  Build $what; $o = Rect; $own = "$($o.Ri - $o.L)x$($o.B - $o.T)"
  [M]::SetWindowPos($h, [IntPtr]::Zero, 40, 30, $r.Ri - $r.L, $r.B - $r.T, 0x14) | Out-Null; [M]::SetForegroundWindow($h) | Out-Null; Rest 700
  $b = Picture; $d = [D]::Diff($a, $b); if ($d -ne 'same') { $b.Save("$out\$what-$('{0:00}' -f $n)-$to-new.png") }
  "typed $what step $n, $to ($dpi): $size, a new one is $own, $d"; Check "$what step $n, $to`: as a new one" $d 'same'; Check "$what step $n, $to`: as large as a new one" $size $own
  Close-It
  [M]::SetWindowPos($mine.h, [IntPtr]::Zero, 40, 30, 0, 0, 0x15) | Out-Null; Rest 300
}
Stop-Process -Id $mine.p.Id -Force; if ($how -eq 'real') { Change 100 }
"$bad failed"; exit $bad
