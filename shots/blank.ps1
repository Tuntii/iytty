. "$PSScriptRoot\lib.ps1"
Add-Type -TypeDefinition 'using System; using System.Runtime.InteropServices; public static class I { [DllImport("user32.dll")] public static extern bool InvalidateRect(IntPtr h, IntPtr r, bool e); [DllImport("user32.dll")] public static extern bool RedrawWindow(IntPtr h, IntPtr r, IntPtr g, uint f); [DllImport("user32.dll")] public static extern IntPtr SendMessageTimeoutW(IntPtr h, uint m, IntPtr w, IntPtr l, uint f, uint t, out IntPtr r); }'
$none = "$env:TEMP\none"; New-Item -ItemType Directory -Force $none | Out-Null
$exe = "$PWD\iytty_new.exe"
# Without anybody looking while they open: six at a time, then what is on the screen of each.
$blank = 0
foreach ($round in 1..6) {
  $all = 1..6 | ForEach-Object { [M]::Start($exe, 'cmd.exe /k prompt $g$g$g$g$g', $none, $null) }
  Rest 2500
  foreach ($p in $all) { $h = [M]::Find($p.Id); $c = [M]::At($h, 3, 3); [M]::Grab($h, 0, 0, 300, 60); $n = 0; foreach ($x in 0..299) { if ([M]::Px($x, 12) -ne 0x0c0c0c) { $n++ } }
    if ($c -ne '0c0c0c' -or $n -lt 5) { $blank++; "blank unwatched: corner $c, $n pixels of text" } }
  $all | ForEach-Object { Stop-Process -Id $_.Id -Force }; Rest 200
}
"note blank windows, unwatched: $blank of 36"
# Looked at from the first moment on.
$blank = 0
foreach ($i in 1..15) {
  $ms = [M]::Open($exe, 'cmd.exe /k prompt $g$g$g$g$g', $none)
  if ($ms -lt 0) { $blank++; $h = [M]::Hwnd; $r = [IntPtr]::Zero
    $answers = [I]::SendMessageTimeoutW($h, 0, [IntPtr]::Zero, [IntPtr]::Zero, 2, 1000, [ref]$r)
    $say = "note blank watched $i`: answers $answers, foreground $([M]::GetForegroundWindow() -eq $h), corner $([M]::At($h, 3, 3))"
    if ($blank -le 2) { [M]::Shot("$out\blank-$i.png", 0, 0, 1400, 900) }
    [I]::InvalidateRect($h, [IntPtr]::Zero, $false) | Out-Null; Rest 300; $say += ", after a paint $([M]::At($h, 3, 3)) $([M]::Cursor($h))"
    [M]::Type($h, 'x'); Rest 300; $say += ", after a key $([M]::At($h, 3, 3)) $([M]::Cursor($h))"
    [M]::SetForegroundWindow($h) | Out-Null; Rest 300; $say += ", in front $([M]::At($h, 3, 3)) $([M]::Cursor($h))"
    [M]::SetWindowPos($h, [IntPtr]::Zero, 0, 0, 900, 500, 0x16) | Out-Null; Rest 300; $say += ", after a resize $([M]::At($h, 3, 3)) $([M]::Cursor($h))"
    $say }
  [M]::Kill()
}
"note blank windows, watched: $blank of 15"
