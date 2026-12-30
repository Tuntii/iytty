# Not to be merged. Does a row that a program writes over whole still go on in the next one, once the window is wider?
import ctypes as C, sys, time
from ctypes import wintypes as W
k = C.WinDLL('kernel32', use_last_error=True); k.GetStdHandle.restype = W.HANDLE
class CI(C.Structure): _fields_ = [('c', W.WCHAR), ('a', W.WORD)]
class SR(C.Structure): _fields_ = [(n, W.SHORT) for n in ('l', 't', 'r', 'b')]
class CO(C.Structure): _fields_ = [('x', W.SHORT), ('y', W.SHORT)]
class BI(C.Structure): _fields_ = [('size', CO), ('at', CO), ('a', W.WORD), ('win', SR), ('most', CO)]
k.CreateFileW.restype = W.HANDLE
h = W.HANDLE(k.CreateFileW('CONOUT$', 0xC0000000, 3, None, 3, 0, None)); n = W.DWORD()
def size():
    b = BI(); k.GetConsoleScreenBufferInfo(h, C.byref(b)); return b
def wide(w): b = size(); ok = k.SetConsoleScreenBufferSize(h, CO(w, b.size.y)); time.sleep(.7); return ok
def clear(): sys.stdout.write('\x1b[2J\x1b[3J\x1b[H'); sys.stdout.flush()
def row(y, w):
    s = C.create_unicode_buffer(w + 1); k.ReadConsoleOutputCharacterW(h, s, w, CO(0, y), C.byref(n)); return s.value
def cells(y, s):
    a = (CI * len(s))(*[CI(c, 7) for c in s]); r = SR(0, y, len(s) - 1, y); k.WriteConsoleOutputW(h, a, CO(len(s), 1), CO(0, 0), C.byref(r))
def fill(y, s): k.FillConsoleOutputCharacterW(h, W.WCHAR(s[0]), len(s), CO(0, y), C.byref(n))
def chars(y, s): k.WriteConsoleOutputCharacterW(h, s, len(s), CO(0, y), C.byref(n))
def nothing(y, s): pass
m = W.DWORD(); k.GetConsoleMode(h, C.byref(m)); k.SetConsoleMode(h, m.value | 7)
out = open(sys.argv[1], 'w'); w0 = size().size.x; out.write(f'{w0} columns\n')
for name, do in (('no call', nothing), ('WriteConsoleOutput', cells), ('FillConsoleOutputCharacter', fill), ('WriteConsoleOutputCharacter', chars)):
    clear(); k.WriteConsoleW(h, 'a' * (w0 + 20), w0 + 20, C.byref(n), None)
    do(0, 'b' * w0); do(1, 'c' * w0); ok = wide(w0 + 30); r = row(0, w0 + 30); g = size().size.x; wide(w0); r2 = row(0, w0), row(1, w0)
    out.write(f"{name}: wider {bool(ok)} {g}, row 0 = {r.count('a')}a {r.count('b')}b {r.count('c')}c; back: {[(x.count('a'), x.count('b'), x.count('c')) for x in r2]}\n"); out.flush()
out.write('end\n'); out.close()
