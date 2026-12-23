$ErrorActionPreference = 'Stop'
$out = "$PWD\out"; New-Item -ItemType Directory -Force $out | Out-Null
Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @"
using System; using System.Drawing; using System.Runtime.InteropServices; using System.Threading;
public static class G {
  [StructLayout(LayoutKind.Sequential)] public struct R { public int L,T,Ri,B; }
  [DllImport("user32.dll")] static extern bool SetProcessDpiAwarenessContext(IntPtr c);
  [DllImport("user32.dll")] public static extern uint GetDpiForWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern uint GetDpiForSystem();
  [DllImport("user32.dll")] public static extern int GetSystemMetrics(int i);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int hh, uint f);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr SendMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll", EntryPoint="GetClassLongPtrW")] static extern IntPtr ClassLong(IntPtr h, int i);
  [DllImport("user32.dll")] static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);
  [DllImport("user32.dll")] static extern bool GetIconInfo(IntPtr i, IntPtr[] o);
  [DllImport("gdi32.dll")] static extern int GetObjectW(IntPtr h, int n, int[] b);
  [DllImport("user32.dll")] static extern int GetDisplayConfigBufferSizes(uint f, out int p, out int m);
  [DllImport("user32.dll")] static extern int QueryDisplayConfig(uint f, ref int p, byte[] ps, ref int m, byte[] ms, IntPtr t);
  [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(int[] h);
  [DllImport("user32.dll")] static extern int DisplayConfigSetDeviceInfo(int[] h);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string d, int n, byte[] m);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int ChangeDisplaySettingsW(byte[] m, uint f);
  public static void Aware() { SetProcessDpiAwarenessContext((IntPtr)(-4)); }
  public static string Mode(int w, int h) { var m=new byte[220]; m[68]=220; string all=""; int r=99; for (int i=0; EnumDisplaySettingsW(null,i,m); i++) { int mw=BitConverter.ToInt32(m,172), mh=BitConverter.ToInt32(m,176); all+=mw+"x"+mh+" "; if (mw==w && mh==h && r!=0) r=ChangeDisplaySettingsW(m,0); } return "mode "+r+" of "+all; }
  // The scale in steps of 100, 125, 150 ..., from the recommended one.
  public static string Scale(int percent) {
    int p,m; GetDisplayConfigBufferSizes(2,out p,out m); var ps=new byte[72*p]; var ms=new byte[64*m]; int q=QueryDisplayConfig(2,ref p,ps,ref m,ms,IntPtr.Zero); if (q!=0||p==0) return "query "+q+" paths "+p;
    int lo=BitConverter.ToInt32(ps,0), hi=BitConverter.ToInt32(ps,4), id=BitConverter.ToInt32(ps,8);
    var g=new int[]{-3,32,lo,hi,id,0,0,0}; int e=DisplayConfigGetDeviceInfo(g); if (e!=0) return "get "+e;
    int[] steps={100,125,150,175,200,225,250,300,350,400,450,500}; int want=Array.IndexOf(steps,percent)+g[5];
    var s=new int[]{-4,24,lo,hi,id,want}; int t=DisplayConfigSetDeviceInfo(s); return "scale "+percent+": min "+g[5]+" now "+g[6]+" max "+g[7]+" set "+want+" result "+t; }
  static string Size(IntPtr i) { if (i==IntPtr.Zero) return "none"; var o=new IntPtr[4]; GetIconInfo(i,o); var b=new int[8]; GetObjectW(o[2],32,b); return b[1]+"x"+b[2]; }
  public static string Icons(IntPtr h) { return "dpi "+GetDpiForWindow(h)+" class icon "+Size(ClassLong(h,-14))+" small "+Size(ClassLong(h,-34))+" own "+Size(SendMessageW(h,0x7F,(IntPtr)1,IntPtr.Zero))+" small "+Size(SendMessageW(h,0x7F,IntPtr.Zero,IntPtr.Zero)); }
  public static void Key(byte k, bool up) { keybd_event(k,0,up?2u:0u,UIntPtr.Zero); }
  public static void Shot(string to) { int w=GetSystemMetrics(0),h=GetSystemMetrics(1); using (var b=new Bitmap(w,h)) { using (var g=Graphics.FromImage(b)) g.CopyFromScreen(0,0,0,0,b.Size); b.Save(to); } Console.WriteLine(to+" "+w+"x"+h); }
}
"@
[G]::Aware()
"explorers $((Get-Process explorer -ErrorAction SilentlyContinue).Count)"
if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer.exe; Start-Sleep 6 }
[G]::Mode(1920, 1080); Start-Sleep 2
$dir = "$PWD\show"; New-Item -ItemType Directory -Force $dir | Out-Null; Copy-Item iytty.exe $dir
function Open-It { $script:p = Start-Process "$dir\iytty.exe" -ArgumentList 'cmd.exe /k prompt $g$s' -PassThru; Start-Sleep 3; $p.Refresh(); $script:h = $p.MainWindowHandle; [G]::SetForegroundWindow($h) | Out-Null; Start-Sleep 1 }
function Show-Files([string]$n) {
  $w = @((New-Object -ComObject Shell.Application).Windows())[0]; $w.Document.CurrentViewMode = 1; $w.Document.IconSize = 96
  [G]::SetWindowPos([IntPtr]$w.HWND, [IntPtr]::Zero, 100, 100, 1100, 620, 0x40) | Out-Null; [G]::SetForegroundWindow([IntPtr]$w.HWND) | Out-Null; [G]::SetWindowPos($h, [IntPtr]::Zero, 1250, 100, 0, 0, 0x11) | Out-Null; Start-Sleep 3
  [G]::Shot("$out\$n-files.png"); [G]::SetWindowPos($h, [IntPtr]::Zero, 100, 60, 0, 0, 0x11) | Out-Null; [G]::SetForegroundWindow($h) | Out-Null; Start-Sleep 1 }
function Show-All([string]$n) {
  if ($n -notmatch 'moved') { Show-Files $n }
  "$n $([G]::Icons($h)) system $([G]::GetDpiForSystem())"
  [G]::Shot("$out\$n.png")
  [G]::Key(0x12, $false); Start-Sleep -Milliseconds 100; [G]::Key(0x09, $false); [G]::Key(0x09, $true); Start-Sleep -Milliseconds 1200
  [G]::Shot("$out\$n-alttab.png"); [G]::Key(0x1B, $false); [G]::Key(0x1B, $true); [G]::Key(0x12, $true); Start-Sleep -Milliseconds 500; [G]::SetForegroundWindow($h) | Out-Null }
[G]::Scale(100); Start-Sleep 3
Start-Process explorer.exe $dir; Start-Sleep 5
Open-It; Show-All '100'
[G]::Scale(150); Start-Sleep 4; Show-All '150-moved'
Stop-Process $p; Start-Sleep 1; Open-It; Show-All '150'
[G]::Scale(100); Start-Sleep 4; Show-All '100-moved'
Stop-Process $p
