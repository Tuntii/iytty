$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type -ReferencedAssemblies System.Drawing, System.Core -TypeDefinition @"
using System; using System.Diagnostics; using System.Drawing; using System.Runtime.InteropServices; using System.Threading; using System.Linq; using System.Collections.Generic;
public static class M {
  [StructLayout(LayoutKind.Sequential)] public struct R { public int L,T,Ri,B; }
  [StructLayout(LayoutKind.Sequential)] public struct P { public int X,Y; }
  [DllImport("user32.dll")] static extern bool SetProcessDpiAwarenessContext(IntPtr c);
  [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out R r);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out R r);
  [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref P p);
  [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsZoomed(IntPtr h);
  [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowExW(IntPtr p, IntPtr a, string c, string t);
  [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint p);
  [DllImport("user32.dll")] public static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern IntPtr SendMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int n);
  [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr a, int x, int y, int w, int hh, uint f);
  [DllImport("user32.dll")] static extern IntPtr GetDC(IntPtr h);
  [DllImport("user32.dll")] static extern int ReleaseDC(IntPtr h, IntPtr d);
  [DllImport("user32.dll")] static extern void keybd_event(byte k, byte s, uint f, UIntPtr e);
  [DllImport("user32.dll")] static extern void mouse_event(uint f, int x, int y, int d, UIntPtr e);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int GetWindowTextW(IntPtr h, System.Text.StringBuilder s, int n);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern bool EnumDisplaySettingsW(string d, int n, byte[] m);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern int ChangeDisplaySettingsW(byte[] m, uint f);
  [DllImport("user32.dll")] public static extern uint GetDpiForWindow(IntPtr h);
  [DllImport("user32.dll")] static extern int GetDisplayConfigBufferSizes(uint f, out int p, out int m);
  [DllImport("user32.dll")] static extern int QueryDisplayConfig(uint f, ref int p, byte[] ps, ref int m, byte[] ms, IntPtr t);
  [DllImport("user32.dll")] static extern int DisplayConfigGetDeviceInfo(int[] h);
  [DllImport("user32.dll")] static extern int DisplayConfigSetDeviceInfo(int[] h);
  [DllImport("gdi32.dll")] static extern IntPtr CreateCompatibleDC(IntPtr d);
  [DllImport("gdi32.dll")] static extern IntPtr CreateDIBSection(IntPtr d, int[] i, uint u, out IntPtr b, IntPtr s, uint o);
  [DllImport("gdi32.dll")] static extern IntPtr SelectObject(IntPtr d, IntPtr o);
  [DllImport("gdi32.dll")] static extern bool BitBlt(IntPtr t, int x, int y, int w, int h, IntPtr f, int fx, int fy, uint r);
  [DllImport("gdi32.dll")] static extern bool GdiFlush();
  static IntPtr mem, bits; const int W=1920, H=1080;
  public static void Aware() { SetProcessDpiAwarenessContext((IntPtr)(-4)); mem=CreateCompatibleDC(IntPtr.Zero); var i=new int[]{40,W,-H,1|32<<16,0,0,0,0,0,0,0}; SelectObject(mem, CreateDIBSection(mem,i,0,out bits,IntPtr.Zero,0)); }
  public static string Mode(int w, int h) { var m=new byte[220]; m[68]=220; int r=99; for (int i=0; EnumDisplaySettingsW(null,i,m); i++) { int mw=BitConverter.ToInt32(m,172), mh=BitConverter.ToInt32(m,176); if (mw==w && mh==h && r!=0) r=ChangeDisplaySettingsW(m,0); } return "mode "+w+"x"+h+": "+r; }
  public static string Scale(int percent) {
    int p,m; GetDisplayConfigBufferSizes(2,out p,out m); var ps=new byte[72*p]; var ms=new byte[64*m]; int q=QueryDisplayConfig(2,ref p,ps,ref m,ms,IntPtr.Zero); if (q!=0||p==0) return "query "+q+" paths "+p;
    int lo=BitConverter.ToInt32(ps,0), hi=BitConverter.ToInt32(ps,4), id=BitConverter.ToInt32(ps,8);
    var g=new int[]{-3,32,lo,hi,id,0,0,0}; int e=DisplayConfigGetDeviceInfo(g); if (e!=0) return "get "+e;
    int[] steps={100,125,150,175,200,225,250,300,350,400,450,500}; int want=Array.IndexOf(steps,percent)+g[5];
    var s=new int[]{-4,24,lo,hi,id,want}; int t=DisplayConfigSetDeviceInfo(s); return "scale "+percent+": "+t; }
  public static int Px(int x, int y) { return Marshal.ReadInt32(bits,(y*W+x)*4)&0xFFFFFF; }
  public static void Grab(IntPtr h, int x, int y, int w, int hh) { var d=GetDC(h); BitBlt(mem,x,y,w,hh,d,x,y,0xCC0020); ReleaseDC(h,d); GdiFlush(); }
  // A pixel of the window's own frame, as rrggbb.
  public static string At(IntPtr h, int x, int y) { Grab(h,x,y,1,1); return Px(x,y).ToString("x6"); }
  public static string Screen(int x, int y) { return At(IntPtr.Zero,x,y); }
  public static IntPtr Find(int pid) { IntPtr h=IntPtr.Zero; while ((h=FindWindowExW(IntPtr.Zero,h,"iytty",null))!=IntPtr.Zero) { uint p; GetWindowThreadProcessId(h,out p); if (p==pid && IsWindowVisible(h)) return h; } return h; }
  static int Sum(int x, int y, int w, int h) { int s=17; for (int j=y;j<y+h;j++) for (int i=x;i<x+w;i++) s=unchecked(s*31+Px(i,j)); return s; }
  // The cursor, a white block: its left, top and width.
  public static int[] Cursor(IntPtr h) { R r; GetClientRect(h,out r); int w=Math.Min(r.Ri,W), hh=Math.Min(r.B,H); if (w<50||hh<50) return null; Grab(h,0,0,w,hh);
    for (int y=0;y+16<hh;y+=4) for (int x=0;x+12<w;x++) if (Px(x,y)==0xFFFFFF) { int n=0; while (n<16 && Px(x+n,y)==0xFFFFFF) n++; if (n>=8 && n<12) { int t=y; while (t>0 && Px(x,t-1)==0xFFFFFF) t--; bool all=true; for (int j=0;j<14&&all;j++) for (int i=0;i<8;i++) if (Px(x+i,t+j)!=0xFFFFFF) { all=false; break; } if (all) return new[]{x,t,n}; } x+=n; } return null; }
  public static Process Start(string exe, string args, string data, string dir) { var i=new ProcessStartInfo(exe,args){UseShellExecute=false}; if (data!=null) i.EnvironmentVariables["APPDATA"]=data; if (dir!=null) i.WorkingDirectory=dir; return Process.Start(i); }
  // Until it has run "exit" and is gone.
  public static double Exit(string exe, string data) { var s=Stopwatch.StartNew(); using (var p=Start(exe,"cmd.exe /c exit",data,null)) p.WaitForExit(20000); return s.Elapsed.TotalMilliseconds; }
  public static Process Last; public static IntPtr Hwnd;
  // Until the prompt and the cursor are in the window.
  public static double Open(string exe, string cmd, string data) { var s=Stopwatch.StartNew(); Last=Start(exe,cmd,data,null); while (s.ElapsedMilliseconds<8000) { var w=Find(Last.Id); if (w!=IntPtr.Zero) { if (w!=Hwnd) { Hwnd=w; SetForegroundWindow(w); Thread.Sleep(12); } var c=Cursor(Hwnd); if (c!=null && c[0]>40) return s.Elapsed.TotalMilliseconds; } } return -1; }
  // The same where the cursor is known to come: only that place is looked at, so that a larger window does not take longer to look through.
  public static double OpenAt(string exe, string cmd, string data, int x, int y) { var s=Stopwatch.StartNew(); Last=Start(exe,cmd,data,null); IntPtr w=IntPtr.Zero; while (s.ElapsedMilliseconds<1500) { if (w==IntPtr.Zero) { w=Find(Last.Id); if (w==IntPtr.Zero) continue; Hwnd=w; SetForegroundWindow(w); } Grab(w,x,y,8,14); bool all=true; for (int j=0;j<14&&all;j+=3) for (int i=0;i<8;i+=3) if (Px(x+i,y+j)!=0xFFFFFF) { all=false; break; } if (all) return s.Elapsed.TotalMilliseconds; } return -1; }
  public static int[] Where(string exe, string cmd, string data) { for (int i=0;i<6;i++) { Open(exe,cmd,data); Thread.Sleep(700); var c=Cursor(Hwnd); Kill(); if (c!=null && c[0]>40) return c; } throw new Exception("no cursor: "+exe+" "+data); }
  public static void Kill() { try { Last.Kill(); Last.WaitForExit(5000); } catch {} }
  public static string Why = "";
  public static List<double> Keys(int n) { var l=new List<double>(); SetForegroundWindow(Hwnd); Thread.Sleep(300); var c=Cursor(Hwnd); if (c==null) { Why="no cursor"; return l; } int typed=0, first=c[0], cw=c[2];
    while (l.Count<n) { int x=c[0], y=c[1]; Grab(Hwnd,x,y,2*cw,16); int was=Sum(x,y,2*cw,16); var s=Stopwatch.StartNew(); PostMessageW(Hwnd,0x100,(IntPtr)0x41,(IntPtr)0x1E0001); PostMessageW(Hwnd,0x101,(IntPtr)0x41,unchecked((IntPtr)(long)0xC01E0001));
      while (true) { Grab(Hwnd,x,y,2*cw,16); if (Sum(x,y,2*cw,16)!=was) break; if (s.ElapsedMilliseconds>2000) { Why="no letter after "+l.Count+" keys, cursor "+x+","+y+" "+cw; return l; } }
      l.Add(s.Elapsed.TotalMilliseconds); c[0]+=cw; Thread.Sleep(30);
      if (++typed==40) { typed=0; PostMessageW(Hwnd,0x100,(IntPtr)0x1B,(IntPtr)0x10001); PostMessageW(Hwnd,0x101,(IntPtr)0x1B,unchecked((IntPtr)(long)0xC0010001)); Thread.Sleep(300); c=Cursor(Hwnd); if (c==null) { Why="no cursor after Esc"; return l; } } }
    return l; }
  public static string Memory() { Last.Refresh(); return (Last.PrivateMemorySize64/1048576.0).ToString("0.0")+" MB private, "+(Last.WorkingSet64/1048576.0).ToString("0.0")+" MB in RAM, "+Last.HandleCount+" handles, CPU "+Last.TotalProcessorTime.TotalMilliseconds+" ms"; }
  public static string Say(List<double> l) { l=l.Where(x=>x>=0).ToList(); var a=l.OrderBy(x=>x).ToArray(); return a.Length==0?"none "+Why:"middle "+a[a.Length/2].ToString("0.00")+" ms, 95% under "+a[(int)(a.Length*0.95)].ToString("0.00")+", best "+a[0].ToString("0.00")+" ("+a.Length+")"; }
  public static void Key(int k, bool up) { keybd_event((byte)k,0,up?2u:0u,UIntPtr.Zero); }
  // Keys held in turn and let go, e.g. Ctrl and comma.
  public static void Press(params int[] ks) { foreach (var k in ks) { Key(k,false); Thread.Sleep(20); } foreach (var k in ks.Reverse()) { Key(k,true); Thread.Sleep(20); } }
  public static void Type(IntPtr h, string s) { foreach (var c in s) { PostMessageW(h,0x102,(IntPtr)c,(IntPtr)1); Thread.Sleep(5); } }
  public static void Mouse(int x, int y, uint f) { SetCursorPos(x,y); Thread.Sleep(30); if (f!=0) mouse_event(f,0,0,0,UIntPtr.Zero); Thread.Sleep(30); }
  public static void Click(int x, int y) { Mouse(x,y,2); Mouse(x,y,4); }
  public static string Title(IntPtr h) { var s=new System.Text.StringBuilder(300); GetWindowTextW(h,s,300); return s.ToString(); }
  public static void Shot(string to, int x, int y, int w, int h) { using (var b=new Bitmap(w,h)) { using (var g=Graphics.FromImage(b)) g.CopyFromScreen(x,y,0,0,b.Size); b.Save(to); } }
}
"@
[M]::Aware()
$out = "$PWD\out"; New-Item -ItemType Directory -Force $out | Out-Null
# Behind everything: a plain colour, or a picture that shows what is let through.
function Backdrop([string]$kind) {
  if ($script:back) { $script:back.Close() }
  $f = New-Object Windows.Forms.Form -Property @{ FormBorderStyle = 'None'; StartPosition = 'Manual'; ShowInTaskbar = $false; Text = 'backdrop' }
  $f.Bounds = New-Object Drawing.Rectangle 0, 0, 1920, 1080
  $b = New-Object Drawing.Bitmap 1920, 1080; $g = [Drawing.Graphics]::FromImage($b)
  if ($kind -eq 'plain') { $g.Clear([Drawing.Color]::FromArgb(0x67, 0x76, 0x7C)) } else {
    $r = New-Object Drawing.Rectangle 0, 0, 1920, 1080
    $l = New-Object Drawing.Drawing2D.LinearGradientBrush $r, ([Drawing.Color]::FromArgb(0x1D, 0x6F, 0x8A)), ([Drawing.Color]::FromArgb(0xE8, 0xA0, 0x4C)), 35
    $g.FillRectangle($l, $r); $font = New-Object Drawing.Font 'Segoe UI', 40
    foreach ($i in 0..11) { $g.DrawString('what is behind the window  ' * 4, $font, [Drawing.Brushes]::White, -60 * ($i % 3), 90 * $i) } }
  $f.BackgroundImage = $b; $f.Show(); $f.SendToBack(); $script:back = $f; Rest 400
}
function Rest([int]$ms) { $s = [Diagnostics.Stopwatch]::StartNew(); while ($s.ElapsedMilliseconds -lt $ms) { [Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 20 } }
# iytty with that text as its settings file.
$script:count = 0
function Open-It([string]$command, [string]$settings, [string]$dir = 'C:\src\iytty', [string]$exe = "$PWD\iytty_new.exe") {
  $script:count++; $script:data = "$env:TEMP\data$($script:count)"; New-Item -ItemType Directory -Force "$data\iytty\themes" | Out-Null
  if ($settings) { [IO.File]::WriteAllText("$data\iytty\settings.txt", $settings) }
  $script:p = [M]::Start($exe, $command, $data, $dir)
  foreach ($i in 1..100) { Rest 100; $script:h = [M]::Find($p.Id); if ($h -ne [IntPtr]::Zero) { break } }
  if ($h -eq [IntPtr]::Zero) { throw "no window: $command" }
  [M]::SetWindowPos($h, [IntPtr]::Zero, 120, 90, 0, 0, 0x5) | Out-Null; [M]::SetForegroundWindow($h) | Out-Null; Rest 1500
}
function Save-Settings([string]$settings) { [IO.File]::WriteAllText("$data\iytty\settings.txt", $settings); Rest 700 }
# The window with 40 pixels around it.
function Shot([string]$name) {
  Rest 100; $r = New-Object M+R; [M]::GetWindowRect($h, [ref]$r) | Out-Null
  $x = [Math]::Max($r.L - 40, 0); $y = [Math]::Max($r.T - 40, 0)
  [M]::Shot("$out\$name.png", $x, $y, [Math]::Min($r.Ri + 40, 1920) - $x, [Math]::Min($r.B + 40, 1080) - $y); "shot $name"
}
function Close-It { if ($p.HasExited) { "ended by itself: $($p.ExitCode)" } else { Stop-Process -Id $p.Id -Force; Rest 200 } }
$script:bad = 0
function Check([string]$what, $got, $want) { if ("$got" -eq "$want") { "ok   $what" } else { "FAIL $what`: got $got, want $want"; $script:bad++ } }
"$([M]::Mode(1920, 1080))"
# The runner's own window is not to be in the pictures.
(New-Object -ComObject Shell.Application).MinimizeAll()
# Nor what Windows says about the runner's paging file.
Get-Process | Where-Object { $_.MainWindowTitle -eq 'System Properties' } | ForEach-Object { "closed $($_.Name)"; $_.CloseMainWindow() | Out-Null }
$k = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'; "transparency was $((Get-ItemProperty $k -ErrorAction SilentlyContinue).EnableTransparency)"
if (-not (Test-Path $k)) { New-Item -Force $k | Out-Null }; Set-ItemProperty $k EnableTransparency 1 -Type DWord
Rest 1500; Get-Process | Where-Object { $_.MainWindowTitle -eq 'System Properties' } | ForEach-Object { $_.CloseMainWindow() | Out-Null }
# A copy of the project as it is on its main branch.
if (-not (Test-Path C:\src\iytty)) {
  $ErrorActionPreference = 'Continue'
  git clone -q --no-tags . C:\src\iytty 2>$null; Push-Location C:\src\iytty
  git checkout -q --detach a73ad93 2>$null; git for-each-ref --format='%(refname)' | ForEach-Object { git update-ref -d $_ 2>$null }
  git update-ref refs/remotes/origin/main a73ad93; git checkout -q -B main a73ad93 2>$null; git branch -q -u origin/main 2>$null
  # Without that commit git fails, and its code would become the script's.
  Pop-Location; $ErrorActionPreference = 'Stop'; $global:LASTEXITCODE = 0 }
