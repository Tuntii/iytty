# A released iytty is made to go wrong inside a function of its own; its crash.txt has to lead back to that function by iytty.pdb.
param([string]$Tag)
$ErrorActionPreference = 'Stop'
$in = New-Item -ItemType Directory "c-$Tag"; foreach ($f in 'iytty.exe', 'iytty.pdb') { curl.exe -fsSL --retry 5 -o "$in\$f" "https://github.com/Tuntii/iytty/releases/download/$Tag/$f" }
$data = New-Item -ItemType Directory "d-$Tag"; $env:APPDATA = $data.FullName; New-Item -ItemType Directory "$data\iytty" | Out-Null; 'updates = off' | Out-File -Encoding ascii "$data\iytty\settings.txt"
Add-Type @'
using System; using System.Collections.Generic; using System.Runtime.InteropServices; using System.Text;
public static class Sym {
  delegate bool Each(IntPtr info, uint size, IntPtr x);
  [DllImport("dbghelp.dll", CharSet=CharSet.Ansi)] static extern bool SymInitialize(IntPtr p, string path, bool all);
  [DllImport("dbghelp.dll")] static extern uint SymSetOptions(uint o);
  [DllImport("dbghelp.dll", CharSet=CharSet.Ansi)] static extern ulong SymLoadModuleEx(IntPtr p, IntPtr f, string image, string name, ulong at, uint size, IntPtr d, uint flags);
  [DllImport("dbghelp.dll", CharSet=CharSet.Ansi)] static extern bool SymEnumSymbols(IntPtr p, ulong at, string mask, Each e, IntPtr x);
  [DllImport("dbghelp.dll")] static extern bool SymFromAddr(IntPtr p, ulong a, out ulong off, IntPtr info);
  [DllImport("dbghelp.dll")] static extern bool SymGetLineFromAddr64(IntPtr p, ulong a, out uint off, IntPtr line);
  [DllImport("kernel32.dll")] static extern IntPtr CreateRemoteThread(IntPtr p, IntPtr s, IntPtr stack, IntPtr start, IntPtr arg, uint f, IntPtr id);
  static IntPtr me = (IntPtr)0x77; const ulong At = 0x10000000;
  static string Name(IntPtr i) { return Marshal.PtrToStringAnsi((IntPtr)(i.ToInt64() + 84)); }
  public static bool Load(string exe, string dir) { SymSetOptions(0x10); return SymInitialize(me, dir, false) && SymLoadModuleEx(me, IntPtr.Zero, exe, null, At, 0, IntPtr.Zero, 0) != 0; }
  public static List<string> Names() { var l = new List<string>(); SymEnumSymbols(me, At, "*", (i, s, x) => { l.Add(((ulong)Marshal.ReadInt64(i, 56) - At) + "|" + Name(i)); return true; }, IntPtr.Zero); return l; }
  public static string Of(ulong rva) {
    var b = Marshal.AllocHGlobal(4096); Marshal.WriteInt32(b, 88); Marshal.WriteInt32(b, 80, 3000); ulong o; string s = "?";
    if (SymFromAddr(me, At + rva, out o, b)) s = Name(b) + "+0x" + o.ToString("x");
    Marshal.WriteInt32(b, 40); uint u; if (SymGetLineFromAddr64(me, At + rva, out u, b)) s += "  " + Marshal.PtrToStringAnsi(Marshal.ReadIntPtr(b, 24)) + ":" + Marshal.ReadInt32(b, 16);
    return s;
  }
  public static bool Run(IntPtr p, long at) { return CreateRemoteThread(p, IntPtr.Zero, IntPtr.Zero, (IntPtr)at, (IntPtr)8, 0, IntPtr.Zero) != IntPtr.Zero; }
}
'@
if (-not [Sym]::Load("$in\iytty.exe", "$in")) { throw 'the pdb does not load' }
$names = [Sym]::Names(); "OUT $Tag names in the pdb: $($names.Count)"
$pick = $names | Where-Object { $_ -match 'Screen.*(#|\.23\.)write' } | Select-Object -First 1
if (-not $pick) { $names | Where-Object { $_ -match 'write' } | Select-Object -First 20; throw 'no such function' }
$rva, $name = $pick -split '\|', 2; "OUT to go wrong in: $name"
$p = Start-Process "$in\iytty.exe" -ArgumentList 'cmd.exe' -PassThru; $h = $p.Handle; Start-Sleep 4; $p.Refresh()
if (-not [Sym]::Run($h, $p.MainModule.BaseAddress.ToInt64() + [long]$rva)) { throw 'no thread' }
foreach ($i in 1..40) { Start-Sleep -Milliseconds 250; if (Test-Path "$data\iytty\crash.txt") { break } }; Start-Sleep 1
Get-Content "$data\iytty\crash.txt" | ForEach-Object { "OUT $_" }
$found = [regex]::Matches((Get-Content "$data\iytty\crash.txt" -Raw), 'iytty\.exe\+0x([0-9a-f]+)') | ForEach-Object { [Sym]::Of([Convert]::ToUInt64($_.Groups[1].Value, 16)) }
$found | ForEach-Object { "OUT   is $_" }
if (-not $p.HasExited) { $p.Kill() }
if ("$(@($found)[0])" -notmatch 'Screen.*write') { throw 'it does not lead back' }
