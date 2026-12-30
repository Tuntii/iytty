# Which ways put a new file in the place of a program that runs, and what a stop in the middle leaves.
$ErrorActionPreference = 'Stop'
Add-Type @'
using System; using System.IO; using System.Runtime.InteropServices; using System.Text; using System.ComponentModel;
public static class Swap {
  [DllImport("kernel32", SetLastError=true, CharSet=CharSet.Unicode)] static extern bool MoveFileExW(string a, string b, uint f);
  [DllImport("kernel32", SetLastError=true, CharSet=CharSet.Unicode)] static extern bool CreateHardLinkW(string a, string b, IntPtr s);
  [DllImport("kernel32", SetLastError=true, CharSet=CharSet.Unicode)] static extern bool ReplaceFileW(string a, string b, string c, uint f, IntPtr x, IntPtr y);
  [DllImport("kernel32", SetLastError=true, CharSet=CharSet.Unicode)] static extern bool MoveFileTransactedW(string a, string b, IntPtr p, IntPtr d, uint f, IntPtr t);
  [DllImport("kernel32", SetLastError=true, CharSet=CharSet.Unicode)] static extern IntPtr CreateFileW(string n, uint a, uint s, IntPtr p, uint c, uint f, IntPtr t);
  [DllImport("kernel32", SetLastError=true)] static extern bool SetFileInformationByHandle(IntPtr h, int k, IntPtr b, int n);
  [DllImport("kernel32")] static extern bool CloseHandle(IntPtr h);
  [DllImport("ktmw32", SetLastError=true, CharSet=CharSet.Unicode)] static extern IntPtr CreateTransaction(IntPtr s, IntPtr u, uint o, uint i, uint f, uint t, string d);
  [DllImport("ktmw32", SetLastError=true)] static extern bool CommitTransaction(IntPtr t);
  static string Said(bool ok) { int e = Marshal.GetLastWin32Error(); return ok ? "ok" : "error " + e + " " + new Win32Exception(e).Message; }
  public static string Over(string from, string to) { return Said(MoveFileExW(from, to, 9)); }
  public static string Replace(string from, string to, string old) { return Said(ReplaceFileW(to, from, old, 0, IntPtr.Zero, IntPtr.Zero)); }
  public static string Link(string name, string of) { return Said(CreateHardLinkW(name, of, IntPtr.Zero)); }
  // FileRenameInfoEx: REPLACE_IF_EXISTS | POSIX_SEMANTICS [| IGNORE_READONLY]
  public static string Posix(string from, string to) {
    IntPtr h = CreateFileW(from, 0x110000, 7, IntPtr.Zero, 3, 0x2000000, IntPtr.Zero); if (h == (IntPtr)(-1)) return "open " + Said(false);
    byte[] n = Encoding.Unicode.GetBytes(to); IntPtr b = Marshal.AllocHGlobal(24 + n.Length); for (int i = 0; i < 24 + n.Length; i++) Marshal.WriteByte(b, i, 0);
    Marshal.WriteInt32(b, 0, 3); Marshal.WriteInt32(b, 16, n.Length); Marshal.Copy(n, 0, (IntPtr)((long)b + 20), n.Length);
    string s = Said(SetFileInformationByHandle(h, 22, b, 24 + n.Length)); CloseHandle(h); return s; }
  public static string Transacted(string from, string to, string old, int end) {
    IntPtr t = CreateTransaction(IntPtr.Zero, IntPtr.Zero, 0, 0, 0, 0, null); if (t == (IntPtr)(-1)) return "transaction " + Said(false);
    string a = Said(MoveFileTransactedW(to, old, IntPtr.Zero, IntPtr.Zero, 1, t));
    string b = a == "ok" ? Said(MoveFileTransactedW(from, to, IntPtr.Zero, IntPtr.Zero, 0, t)) : "-";
    if (end == 1) System.Diagnostics.Process.GetCurrentProcess().Kill();
    string c = b == "ok" && end == 0 ? Said(CommitTransaction(t)) : "not"; CloseHandle(t);
    return "away: " + a + ", in: " + b + ", commit: " + c; }
}
'@
"$([Environment]::OSVersion.VersionString) $((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').DisplayVersion) $((Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion').ProductName)"
$at = "$env:TEMP\swap"; New-Item -ItemType Directory -Force $at | Out-Null; "$((Get-Volume -FilePath $at).FileSystemType)"
$x = "$at\it.exe"; $n = "$at\it.exe.new"; $o = "$at\it.exe.old"
function Way($what, [scriptblock]$do) {
  Remove-Item "$at\it*" -Force -ErrorAction SilentlyContinue
  Copy-Item "$env:windir\System32\PING.EXE" $x; Copy-Item "$env:windir\System32\where.exe" $n
  $p = Start-Process $x -ArgumentList '-n 60 127.0.0.1' -PassThru -WindowStyle Hidden; $h = $p.Handle; Start-Sleep -Milliseconds 500
  $r = & $do
  $is = if (-not (Test-Path $x)) { 'NOTHING' } elseif ((Get-FileHash $x).Hash -eq (Get-FileHash "$env:windir\System32\where.exe").Hash) { 'the new one' } else { 'the old one' }
  "$what`: $r => in place: $is, runs on: $(-not $p.HasExited), files: $((Get-ChildItem "$at\it*").Name)"
  if (-not $p.HasExited) { $p.Kill(); $p.WaitForExit() }
}
# The same code in a process of its own that ends in the middle.
$code = [IO.File]::ReadAllText($PSCommandPath); $from = $code.IndexOf("Add-Type @'"); $to = $code.IndexOf("`n'@") + 3
($code.Substring($from, $to - $from) + "`n[Swap]::Transacted('$n', '$x', '$o', 1)") | Out-File -Encoding ascii "$at\dies.ps1"
Way 'MoveFileEx over it' { [Swap]::Over($n, $x) }
Way 'POSIX rename over it' { [Swap]::Posix($n, $x) }
Way 'hard link kept, MoveFileEx over it' { "$([Swap]::Link($o, $x)), $([Swap]::Over($n, $x))" }
Way 'hard link kept, POSIX rename over it' { "$([Swap]::Link($o, $x)), $([Swap]::Posix($n, $x))" }
Way 'ReplaceFile' { [Swap]::Replace($n, $x, $o) }
Way 'one transaction' { [Swap]::Transacted($n, $x, $o, 0) }
Way 'a transaction without its end' { [Swap]::Transacted($n, $x, $o, 2) }
Way 'a program killed in its transaction' { $q = Start-Process powershell -ArgumentList "-NoProfile -File `"$at\dies.ps1`"" -PassThru -Wait -WindowStyle Hidden; "exit $($q.ExitCode)" }
