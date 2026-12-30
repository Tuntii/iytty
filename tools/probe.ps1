$ErrorActionPreference = 'Stop'
Add-Type @'
using System; using System.Runtime.InteropServices; using System.Threading;
public static class W {
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
  public static void Type(IntPtr h, string s) { foreach (char c in s) { PostMessageW(h, 0x102, (IntPtr)c, (IntPtr)1); Thread.Sleep(5); } }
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
foreach ($shell in 'cmd.exe /k', 'powershell.exe -NoLogo -NoProfile', '"C:\Program Files\Git\bin\bash.exe" --norc -i') {
  $p = Start-Process "$at\iytty.exe" -ArgumentList $shell -WorkingDirectory $at -PassThru
  foreach ($i in 1..100) { Start-Sleep -Milliseconds 100; $p.Refresh(); if ($p.MainWindowHandle -ne [IntPtr]::Zero) { break } }
  $h = $p.MainWindowHandle; [void][W]::SetForegroundWindow($h); Start-Sleep 5
  $bash = $shell -match 'bash'
  foreach ($n in 100, 2000, 14000) {
    $text = Text $n; Set-Clipboard -Value $text
    $out = "$at\o.txt"; Remove-Item $out -ErrorAction SilentlyContinue
    if ($bash) { [W]::Type($h, "cat > o.txt`r") } else { [W]::Type($h, "python r.py o.txt`r") }
    Start-Sleep 2; $w = [Diagnostics.Stopwatch]::StartNew(); [W]::RightClick($h); Start-Sleep 1
    [W]::Type($h, $(if ($bash) { [string][char]4 } else { "$([char]26)`r" }))
    $limit = 40
    while ($w.Elapsed.TotalSeconds -lt $limit) { Start-Sleep -Milliseconds 500; try { $got = [IO.File]::ReadAllText($out) } catch { $got = '' }; if ($got.Length -ge $text.Length) { break } }
    $got = $got.Replace("`r", '')
    $d = 0; while ($d -lt $got.Length -and $d -lt $text.Length -and $got[$d] -eq $text[$d]) { $d++ }
    "$shell, $($text.Length) chars: got $($got.Length), same up to $d, $([int]$w.Elapsed.TotalSeconds) s"
    if ($got -cne $text -and $d -lt $got.Length) { "  there: " + (($got.Substring($d, [Math]::Min(20, $got.Length - $d)).ToCharArray() | ForEach-Object { '{0:X4}' -f [int]$_ }) -join ' ') }
  }
  Stop-Process -Id $p.Id -Force
}
