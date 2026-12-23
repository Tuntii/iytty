. "$PSScriptRoot\lib.ps1"
Get-Item *.pdb -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Name) $($_.Length)" }
Add-Type -TypeDefinition @"
using System; using System.Runtime.InteropServices;
public static class X {
  [DllImport("kernel32.dll")] static extern IntPtr OpenProcess(uint a, bool i, int p);
  [DllImport("kernel32.dll")] static extern IntPtr CreateRemoteThread(IntPtr p, IntPtr s, UIntPtr n, IntPtr f, IntPtr a, uint c, IntPtr id);
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr FindWindowW(string c, string t);
  // A thread that starts where there is nothing.
  public static bool Fault(int p) { return CreateRemoteThread(OpenProcess(0x1FFFFF,false,p),IntPtr.Zero,UIntPtr.Zero,(IntPtr)0x1230,IntPtr.Zero,0,IntPtr.Zero)!=IntPtr.Zero; }
}
"@
Backdrop 'plain'; Open-It 'cmd.exe'; [M]::Type($h, 'dir'); [M]::Press(0x0D); Rest 800
"started: $([X]::Fault($p.Id))"; Rest 2500
$box = [X]::FindWindowW('#32770', 'iytty'); Check 'a box' ($box -ne [IntPtr]::Zero) $true; Shot 'x-box'
Get-ChildItem -Recurse -Filter crash.txt $env:TEMP, $env:APPDATA, . -ErrorAction SilentlyContinue | Select-Object -First 1 | ForEach-Object { $_.FullName; Get-Content $_.FullName; Copy-Item $_.FullName out\crash.txt }
[M]::SetForegroundWindow($box) | Out-Null; [M]::Press(0x0D); Check 'it ends' ($p.WaitForExit(5000)) $true; Check 'with' $p.ExitCode 1
# What a panic leaves: the test says it.
$q = Start-Process iyi -ArgumentList 'build --release test/crash_test.iyi -o crash_test.exe' -PassThru -NoNewWindow; $x = $q.Handle; $q.WaitForExit(); .\crash_test.exe
Check 'the test' $LASTEXITCODE 0
"$bad failed"; exit $bad
