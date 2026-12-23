# Two real displays of two scales: a window dragged from one to the other and back.
param([string]$what = 'term')
. "$PSScriptRoot\lib.ps1"
Add-Type -ReferencedAssemblies System.Drawing @'
using System; using System.Drawing; using System.Drawing.Imaging; using System.Runtime.InteropServices; using System.Text;
public static class D2 {
  [StructLayout(LayoutKind.Sequential)] public struct P { public int X, Y; }
  [StructLayout(LayoutKind.Sequential, CharSet=CharSet.Unicode)] public struct Info { public int Size, L, T, R, B, WL, WT, WR, WB; public uint F; [MarshalAs(UnmanagedType.ByValTStr, SizeConst=32)] public string Name; }
  [DllImport("user32.dll")] static extern IntPtr MonitorFromWindow(IntPtr h, uint f);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern bool GetMonitorInfoW(IntPtr m, ref Info i);
  [DllImport("user32.dll")] static extern int GetDisplayConfigBufferSizes(uint f, out int p, out int m);
  [DllImport("user32.dll")] static extern int QueryDisplayConfig(uint f, ref int p, byte[] ps, ref int m, byte[] ms, IntPtr t);
  [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(byte[] h);
  [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(int[] h);
  [DllImport("user32.dll")] static extern int DisplayConfigSetDeviceInfo(int[] h);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string d, int n, byte[] m);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int ChangeDisplaySettingsExW(string d, byte[] m, IntPtr h, uint f, IntPtr l);
  public static Info On(IntPtr h) { var i=new Info(); i.Size=Marshal.SizeOf(typeof(Info)); GetMonitorInfoW(MonitorFromWindow(h,2),ref i); return i; }
  public static string Mode(string d, int w, int h) { var m=new byte[220]; m[68]=220; int r=99; for (int i=0; EnumDisplaySettingsW(d,i,m); i++) if (r!=0 && BitConverter.ToInt32(m,172)==w && BitConverter.ToInt32(m,176)==h) r=ChangeDisplaySettingsExW(d,m,IntPtr.Zero,1,IntPtr.Zero); return d+" "+w+"x"+h+": "+r; }
  public static string Scale(string name, int percent) {
    int p,m; GetDisplayConfigBufferSizes(2,out p,out m); var ps=new byte[72*p]; var ms=new byte[64*m]; QueryDisplayConfig(2,ref p,ps,ref m,ms,IntPtr.Zero); var said="";
    for (int i=0;i<p;i++) { int lo=BitConverter.ToInt32(ps,72*i), hi=BitConverter.ToInt32(ps,72*i+4), id=BitConverter.ToInt32(ps,72*i+8);
      var b=new byte[84]; BitConverter.GetBytes(1).CopyTo(b,0); BitConverter.GetBytes(84).CopyTo(b,4); BitConverter.GetBytes(lo).CopyTo(b,8); BitConverter.GetBytes(hi).CopyTo(b,12); BitConverter.GetBytes(id).CopyTo(b,16); DisplayConfigGetDeviceInfo(b);
      var n=Encoding.Unicode.GetString(b,20,64).TrimEnd('\0'); if (n!=name) { said+=n+" "; continue; }
      var g=new int[]{-3,32,lo,hi,id,0,0,0}; DisplayConfigGetDeviceInfo(g); int[] steps={100,125,150,175,200,225,250,300,350,400,450,500};
      return name+" "+percent+"%: "+DisplayConfigSetDeviceInfo(new int[]{-4,24,lo,hi,id,Array.IndexOf(steps,percent)+g[5]})+" (from "+g[5]+" to "+g[7]+")"; }
    return "no "+name+" in "+said; }
  public static Bitmap Take(int x, int y, int w, int h) { var b=new Bitmap(w,h,PixelFormat.Format32bppRgb); using (var g=Graphics.FromImage(b)) g.CopyFromScreen(x,y,0,0,b.Size); return b; }
  static int[] Bits(Bitmap b) { var d=b.LockBits(new Rectangle(0,0,b.Width,b.Height),ImageLockMode.ReadOnly,PixelFormat.Format32bppRgb); var a=new int[b.Width*b.Height]; Marshal.Copy(d.Scan0,a,0,a.Length); b.UnlockBits(d); return a; }
  public static string Diff(Bitmap a, Bitmap b) { if (a.Size!=b.Size) return "sizes "+a.Size+" "+b.Size; var x=Bits(a); var y=Bits(b); int n=0,l=99999,t=99999,r=0,o=0; for (int i=0;i<x.Length;i++) if (((x[i]^y[i])&0xFFFFFF)!=0) { n++; int px=i%a.Width, py=i/a.Width; l=Math.Min(l,px); t=Math.Min(t,py); r=Math.Max(r,px); o=Math.Max(o,py); } return n==0?"same":n+" pixels in "+l+","+t+" to "+r+","+o; }
}
'@
$ErrorActionPreference = 'Continue'; & "$PSScriptRoot\second.ps1" *>&1 | Where-Object { "$_" -match 'displays|code' } | ForEach-Object { "$_" }; $ErrorActionPreference = 'Stop'
# Windows asks what to do with the new display, and has the keyboard until then.
Rest 3000; [M]::Press(0x1B); Rest 800
"typed $([D2]::Mode('\\.\DISPLAY2', 3840, 2160))"; Rest 2500
[Windows.Forms.Screen]::AllScreens | ForEach-Object { "typed $($_.DeviceName) $($_.Bounds)" }
"typed $([D2]::Scale('\\.\DISPLAY1', 100))"
$set = "window-columns = 90`nwindow-rows = 24`ncursor-blink = off`ncursor-color = #ff00ff`nwindow-radius = 0`nshell = cmd.exe /k `"prompt `$g`$s`"`n"
[IO.File]::WriteAllText('C:\src\text.txt', "$([char]27)[32mgreen$([char]27)[0m $([char]27)[4munder$([char]27)[0m`r`n+--------+  a box`r`n|        |`r`n+--------+`r`n1234567890 the quick brown fox jumps over the lazy dog`r`n")
function Say-It([string]$s) { [M]::Type($h, $s); [M]::Press(0x0D); Rest 500 }
function Build([string]$name) {
  Open-It 'cmd.exe /k "prompt $g$s"' $set 'C:\src'
  if ($name -ne 'page') { Say-It 'type C:\src\text.txt'; Say-It 'title one' }
  if ($name -eq 'panes') { [M]::Press(0x11, 0x10, 0x54); Rest 900; Say-It 'type C:\src\text.txt'; Say-It 'title two'; [M]::Press(0x12, 0x10, 0xBB); Rest 900; Say-It 'type C:\src\text.txt'; Say-It 'title three' }
  if ($name -eq 'find') { [M]::Press(0x11, 0x10, 0x46); Rest 300; [M]::Type($h, 'the'); Rest 500 }
  if ($name -eq 'page') { [M]::Press(0x11, 0xBC); Rest 900; [M]::Press(0x28); [M]::Press(0x28); Rest 200 }
}
function Rect { $r = New-Object M+R; [M]::GetWindowRect($h, [ref]$r) | Out-Null; $r }
function Picture { $r = Rect; [M]::SetCursorPos(5, 5) | Out-Null; Rest 300; [D2]::Take($r.L, $r.T, $r.Ri - $r.L, $r.B - $r.T) }
# By its bar with the mouse, in small steps, as a hand does.
function Drag([int]$tox, [int]$toy) { # where the mouse ends
  $r = Rect; $k = [M]::GetDpiForWindow($h) / 96; $x = $r.L + [int](($r.Ri - $r.L) * 0.7); $y = $r.T + [int](12 * $k)
  [M]::SetForegroundWindow($h) | Out-Null; [M]::Mouse($x, $y, 2); $dx = $tox - $x; $dy = $toy - $y
  foreach ($i in 1..30) { [M]::Mouse($x + [int]($dx * $i / 30), $y + [int]($dy * $i / 30), 0); Rest 15 }
  Rest 200; [M]::Mouse($x + $dx, $y + $dy, 4); Rest 900
}
foreach ($percent in 150, 200, 125) {
  "typed $([D2]::Scale('\\.\DISPLAY2', $percent))"; Rest 2000
  Build $what; $s1 = [Windows.Forms.Screen]::AllScreens | Where-Object DeviceName -eq '\\.\DISPLAY1' | ForEach-Object Bounds; $s2 = [D2]::On($h)
  [M]::SetWindowPos($h, [IntPtr]::Zero, 60, 60, 0, 0, 0x15) | Out-Null; Rest 700
  $r = Rect; $w0 = $r.Ri - $r.L; $h0 = $r.B - $r.T; $a0 = Picture; $a0.Save("$out\$what-$percent-0-here.png")
  $right = [Windows.Forms.Screen]::AllScreens | Where-Object DeviceName -eq '\\.\DISPLAY2' | ForEach-Object Bounds
  foreach ($round in 1, 2) {
    Drag ($right.X + 1700) ($right.Y + 200); $there = [D2]::On($h).Name; $r = Rect; $size = "$($r.Ri - $r.L)x$($r.B - $r.T)"; $a = Picture; $a.Save("$out\$what-$percent-$round-there.png")
    "typed $what $percent round $round`: on $there at $($r.L),$($r.T), $size, dpi $([M]::GetDpiForWindow($h))"
    Check "$what $percent round $round came to the other display" $there '\\.\DISPLAY2'
    Check "$what $percent round $round keeps its 90 by 24" $size @{ 150 = '1308x774'; 200 = '1774x1024'; 125 = '1120x638' }[$percent]
    # A new one there, in the same place.
    $mine = @{ p = $p; h = $h; data = $data }; [M]::SetWindowPos($h, [IntPtr]::Zero, 5, 1500, 0, 0, 0x15) | Out-Null
    Build $what; [M]::SetWindowPos($h, [IntPtr]::Zero, $r.L, $r.T, 0, 0, 0x15) | Out-Null; Rest 900; [M]::SetForegroundWindow($h) | Out-Null; Rest 300
    $o = Rect; $own = "$($o.Ri - $o.L)x$($o.B - $o.T)"; $b = Picture; $d = [D2]::Diff($a, $b); if ($d -ne 'same') { $b.Save("$out\$what-$percent-$round-new.png") }
    Check "$what $percent round $round as a new one that was moved there" "$size $d" "$own same"
    Close-It; $p = $mine.p; $h = $mine.h; $data = $mine.data
    [M]::SetWindowPos($h, [IntPtr]::Zero, $r.L, $r.T, 0, 0, 0x15) | Out-Null; Rest 500
    Drag 700 90; [M]::SetWindowPos($h, [IntPtr]::Zero, 60, 60, 0, 0, 0x15) | Out-Null; Rest 500; $r = Rect; $a = Picture; $a.Save("$out\$what-$percent-$round-back.png")
    Check "$what $percent round $round back as it was" "$($r.Ri - $r.L)x$($r.B - $r.T) $([D2]::Diff($a0, $a) -replace '^\d pixels in 0,0 to 3,3$', 'same')" "$($w0)x$h0 same"
  }
  Close-It
}
# Filling the second display, and back.
Build $what; [M]::SetWindowPos($h, [IntPtr]::Zero, $right.X + 100, $right.Y + 100, 0, 0, 0x15) | Out-Null; Rest 800; $before = Rect
[M]::ShowWindow($h, 3) | Out-Null; Rest 900; $i = [D2]::On($h); $r = Rect; $in = New-Object M+R; [M]::GetClientRect($h, [ref]$in) | Out-Null; $a = [D2]::Take($i.L, $i.T, $i.R - $i.L, $i.B - $i.T); $a.Save("$out\$what-filled.png")
"typed filled: client $($in.Ri)x$($in.B), room $($i.WR - $i.WL)x$($i.WB - $i.WT), display $($i.R - $i.L)x$($i.B - $i.T)"
[M]::ShowWindow($h, 9) | Out-Null; Rest 900; $r = Rect; Check "$what as it was before" "$($r.Ri - $r.L)x$($r.B - $r.T)" "$($before.Ri - $before.L)x$($before.B - $before.T)"
Close-It; "$bad failed"; exit $bad
