$ErrorActionPreference = 'Stop'
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Threading;
public static class W {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  public static void Type(IntPtr h, string s) { foreach (char c in s) { PostMessageW(h, 0x102, (IntPtr)c, (IntPtr)1); Thread.Sleep(5); } }
  [DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr FindWindowW(string c, string t);
  public static void Paste(IntPtr h) { PostMessageW(h, 0x111, (IntPtr)0xFFF1, IntPtr.Zero); }
  public static void RightClick(IntPtr h) { IntPtr at = (IntPtr)(150 << 16 | 150); PostMessageW(h, 0x204, (IntPtr)2, at); PostMessageW(h, 0x205, IntPtr.Zero, at); }
}
'@
$at = "$env:TEMP\probe"; New-Item -ItemType Directory -Force "$at\iytty" | Out-Null; $env:APPDATA = $at
"confirm-close = off`nupdates = off`nconfirm-paste = off`n" | Out-File -Encoding ascii "$at\iytty\settings.txt"
Invoke-WebRequest https://github.com/Tuntii/iytty/releases/download/v0.27.0/iytty.exe -OutFile "$at\iytty.exe"
# Turkish letters, emoji, a tab, and a long line now and then.
$turk = -join ([char[]](0x11F,0xFC,0x15F,0x131,0xF6,0xE7,0x130)); $emoji = [char]::ConvertFromUtf32(0x1F600)
function Text($lines) { $b = New-Object Text.StringBuilder; foreach ($i in 1..$lines) { [void]$b.Append("$i`t$turk $emoji " + ('x' * $(if ($i % 50) { 60 } else { 700 })) + "`n") }; $b.ToString() }
'import sys; open(sys.argv[1], "w", encoding="utf-8", newline="\n").write(sys.stdin.read())' | Out-File -Encoding ascii "$at\r.py"
$b = 'C:\Program Files\Git\bin\bash.exe'
foreach ($term in 'conhost') {
  foreach ($n in 250, 1000, 2000) {
    $text = Text $n; Set-Clipboard -Value $text
    $out = "$at\o.txt"; Remove-Item $out -ErrorAction SilentlyContinue
    $p = if ($term -eq 'iytty') { Start-Process "$at\iytty.exe" -ArgumentList "`"$b`" --norc -i" -WorkingDirectory $at -PassThru } else { Start-Process conhost.exe -ArgumentList "`"$b`" --norc -i" -WorkingDirectory $at -PassThru }
    foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $p.Refresh(); if ($p.MainWindowHandle -ne [IntPtr]::Zero -or ($term -eq 'conhost' -and $i -gt 30)) { break } }
    $h = $p.MainWindowHandle; if ($term -eq 'conhost') { $h = [W]::FindWindowW('ConsoleWindowClass', $null) }; [void][W]::SetForegroundWindow($h); Start-Sleep 5
    "$term window $h"
    [W]::Type($h, "cat > o.txt`r"); Start-Sleep 2; $w = [Diagnostics.Stopwatch]::StartNew()
    if ($term -eq 'iytty') { [W]::RightClick($h) } else { [W]::Paste($h) }
    Start-Sleep -Milliseconds 500; [W]::Type($h, [string][char]4)
    while ($w.Elapsed.TotalSeconds -lt 60) { Start-Sleep -Milliseconds 500; $len = (Get-Item $out -ErrorAction SilentlyContinue).Length; try { $got = [IO.File]::ReadAllText($out) } catch { $got = '' }; if ($got.Length -ge $text.Length) { break } }
    "$term, $($text.Length) chars: got $($got.Length), size $len, $([Math]::Round($w.Elapsed.TotalSeconds,1)) s"
    Stop-Process -Id $p.Id -Force; Get-Process bash, cat -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
  }
}
