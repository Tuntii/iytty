# Not to be merged. How fast does Git Bash's cat take keys that wait in the console? The same in every terminal.
import ctypes as C, os, subprocess, sys, time
from ctypes import wintypes as W
k = C.WinDLL('kernel32'); k.CreateFileW.restype = W.HANDLE
class Key(C.Structure): _fields_ = [('down', W.BOOL), ('n', W.WORD), ('vk', W.WORD), ('scan', W.WORD), ('u', W.WCHAR), ('held', W.DWORD)]
class Rec(C.Structure): _fields_ = [('kind', W.WORD), ('key', Key)]
h = W.HANDLE(k.CreateFileW('CONIN$', 0xC0000000, 3, None, 3, 0, None)); n = W.DWORD(); out = open(sys.argv[1], 'w')
for size in (20000, 80000):
    o = f'o{size}.txt'; p = subprocess.Popen([r'C:\Program Files\Git\bin\bash.exe', '-c', f'cat > {o}']); time.sleep(2)
    text = (('x' * 79 + '\r') * (size // 80)); recs = []
    for c in text:
        for d in (1, 0): recs.append(Rec(1, Key(d, 1, 13 if c == '\r' else 0x58, 0, c, 0)))
    a = (Rec * len(recs))(*recs); t = time.time(); i = 0
    while i < len(recs):
        m = min(4096, len(recs) - i); k.WriteConsoleInputW(h, C.byref(a, i * C.sizeof(Rec)), m, C.byref(n)); i += n.value
    fed = time.time() - t
    while time.time() - t < 45 and os.path.getsize(o) < size: time.sleep(.05)
    out.write(f'{size}: fed in {fed:.1f} s, {os.path.getsize(o)} there after {time.time() - t:.1f} s\n'); out.flush()
    subprocess.run(['taskkill', '/F', '/IM', 'cat.exe'], capture_output=True); p.wait()
out.write('end\n')
