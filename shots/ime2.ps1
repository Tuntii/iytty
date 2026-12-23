. "$PSScriptRoot\lib.ps1"
# Real input methods: can they be had here, and where are their boxes?
$ErrorActionPreference = 'Continue'
"modules: $((Get-Module -ListAvailable International, LanguagePackManagement | ForEach-Object Name) -join ' ')"
"ctfmon: $((Get-Process ctfmon -ErrorAction SilentlyContinue | Measure-Object).Count), session $((Get-Process -Id $PID).SessionId)"
"services: $((Get-Service wuauserv, bits, TabletInputService, TextInputManagementService -ErrorAction SilentlyContinue | ForEach-Object { "$($_.Name)=$($_.Status)/$($_.StartType)" }) -join ' ')"
Get-ChildItem C:\Windows\IME, C:\Windows\System32\IME -ErrorAction SilentlyContinue | ForEach-Object { "has $($_.FullName)" }
Set-Service wuauserv -StartupType Manual; Start-Service wuauserv
foreach ($l in 'ja-JP', 'ko-KR', 'zh-CN') {
  $s = [Diagnostics.Stopwatch]::StartNew()
  $j = Start-Job { try { "restart $((Add-WindowsCapability -Online -Name "Language.Basic~~~$($using:l)~0.0.1.0" -ErrorAction Stop).RestartNeeded)" } catch { $_.Exception.Message } }
  if (Wait-Job $j -Timeout 300) { "$l`: $(Receive-Job $j), $([int]$s.Elapsed.TotalSeconds) s" } else { "$l`: not there after 300 s"; if ($l -eq 'ja-JP') { exit 0 } }
}
Get-ChildItem C:\Windows\IME, C:\Windows\System32\IME -ErrorAction SilentlyContinue | ForEach-Object { "now $($_.FullName)" }
$all = New-WinUserLanguageList en-US; 'ja-JP', 'ko-KR', 'zh-CN' | ForEach-Object { $all.Add($_) }; Set-WinUserLanguageList $all -Force
Get-WinUserLanguageList | ForEach-Object { "$($_.LanguageTag): $($_.InputMethodTips -join ' ')" }
if (-not (Get-Process ctfmon -ErrorAction SilentlyContinue)) { Start-Process ctfmon.exe }
Rest 3000; "ctfmon: $((Get-Process ctfmon -ErrorAction SilentlyContinue | Measure-Object).Count)"
Add-Type -Namespace W -Name I -MemberDefinition '[DllImport("user32.dll", CharSet=CharSet.Unicode)] public static extern IntPtr LoadKeyboardLayoutW(string n, uint f); [DllImport("user32.dll")] public static extern IntPtr GetKeyboardLayout(uint t); [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, IntPtr p); [DllImport("imm32.dll")] public static extern IntPtr ImmGetDefaultIMEWnd(IntPtr h);'
function Layout { '{0:x8}' -f ([W.I]::GetKeyboardLayout([W.I]::GetWindowThreadProcessId($h, [IntPtr]::Zero)).ToInt64() -band 0xffffffffL) }
function Text([string]$keys) { foreach ($c in $keys.ToUpper().ToCharArray()) { [M]::Press([int]$c); Rest 60 }; Rest 500 }
function Whole([string]$name) { [M]::Shot("$out\$name.png", 0, 0, 1920, 1080) }
Backdrop 'plain'
Add-Type -Namespace W -Name G -MemberDefinition '[StructLayout(LayoutKind.Sequential)] public struct GUI { public int size; public int flags; public IntPtr active, focus, capture, menu, move, caret; public int l, t, r, b; } [DllImport("user32.dll")] public static extern bool GetGUIThreadInfo(uint t, ref GUI g);'
function Caret { $g = New-Object W.G+GUI; $g.size = 72; [W.G]::GetGUIThreadInfo([W.I]::GetWindowThreadProcessId($h, [IntPtr]::Zero), [ref]$g) | Out-Null; if ($g.caret -eq [IntPtr]::Zero) { 'no caret' } else { "caret $($g.l),$($g.t) $($g.r - $g.l)x$($g.b - $g.t)" } }
function Pick([string]$c, [string]$tag) {
  $l = [W.I]::LoadKeyboardLayoutW($c, 1); [M]::PostMessageW($h, 0x50, [IntPtr]::Zero, $l) | Out-Null; Rest 1500
  $w = [W.I]::ImmGetDefaultIMEWnd($h); "$tag`: layout $(Layout)"
  # Open the input method: IMC_SETOPENSTATUS, IMC_SETCONVERSIONMODE.
  if ($w -ne [IntPtr]::Zero) { [M]::SendMessageW($w, 0x283, [IntPtr]6, [IntPtr]1) | Out-Null; [M]::SendMessageW($w, 0x283, [IntPtr]2, [IntPtr]$(if ($tag -eq 'ja') { 9 } else { 1 })) | Out-Null }; Rest 500
}
"$([M]::Scale(150))"; Rest 2500
Open-It 'cmd.exe /k "prompt $g$s"' ''
$r = New-Object M+R; [M]::GetWindowRect($h, [ref]$r) | Out-Null
# At the display's lower edge: the box has to go above the letter.
[M]::SetWindowPos($h, [IntPtr]::Zero, 60, 1030 - ($r.B - $r.T), 0, 0, 0x5) | Out-Null; Rest 500
[M]::Press(0x12, 0x10, 0xBB); Rest 1500
[M]::Type($h, '1..60 | % { "line $_" }' + "`r"); Rest 1500
Pick '00000411' 'ja'; [M]::Type($h, 'echo '); Text 'nihongo'; [M]::Press(0x20); Rest 500; [M]::Press(0x20); Rest 700; Whole 'j-low'; "low: $(Caret)"; [M]::Press(0x0D); Rest 500
# Scrolled back, then typing: the newest line is there again.
[M]::Press(0x0D); Rest 500; [M]::Press(0x10, 0x21); Rest 500; Whole 'j-back-1'; Text 'nihongo'; Whole 'j-back-2'; "back: $(Caret)"
# In another window while it is being typed, and back.
[M]::SetForegroundWindow($script:back.Handle) | Out-Null; $script:back.Activate(); Rest 800; Whole 'j-away'; "away: $(Caret)"; [M]::SetForegroundWindow($h) | Out-Null; Rest 800; Text 'a'; Whole 'j-again'; "again: $(Caret)"; Close-It
"$([M]::Scale(100))"
exit 0
