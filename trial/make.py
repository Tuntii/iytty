# Makes what the trial shows and measures. Run: python make.py REPO OUT MAGICK
import base64, os, subprocess, sys
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

repo, out, magick = sys.argv[1:]
os.makedirs(out, exist_ok=True)
E = "\x1b"


def put(name, s):
    with open(f"{out}/{name}", "wb") as f:
        f.write(s if isinstance(s, bytes) else s.encode())


# Ligatures: what one sees, a real program's source, a row full of signs, letters in many colours.
def c(n, s):
    return f"{E}[38;5;{n}m{s}{E}[0m"


op = lambda s: c(80, s)
show = [
    c(244, "// the same text, the same font"), "",
    c(176, "const ") + "even = (n) " + op("=>") + " n % 2 " + op("===") + " 0;",
    c(176, "if ") + "(a " + op("!=") + " b " + op("&&") + " b " + op(">=") + " c " + op("||") + " c " + op("<=") + " d) " + c(176, "return ") + "x" + op("->") + "next;",
    "list " + op("|>") + " map(f) " + op("|>") + " sum   a " + op("<-") + " b   x " + op(":=") + " 1   n" + op("++") + "   " + op("<!--") + " x " + op("-->"),
    c(244, "/* 0xFF */") + "  " + c(114, '"https://www.example.com"') + "  a " + op("!==") + " b  a " + op("=>>") + " b  " + op("::"), "",
    "plain:  => != === -> |> <= >= && ||",
    f"{E}[1mbold:   => != === -> |> <= >= && ||{E}[0m",
    f"{E}[3mitalic: => != === -> |> <= >= && ||{E}[0m"]
put("show.txt", "\r\n".join(show) + f"{E}[?25l")
src = "".join(open(f"{repo}/iytty/{f}", encoding="utf-8").read() for f in ("term.iyi", "win/renderer.iyi", "screen.iyi"))
put("source.txt", src.replace("\r", "").replace("\n", "\r\n"))
signs = "a => b != c === d -> e |> f <= g >= h && i || j "
put("signs.txt", "\r\n".join((signs[k % 48:] + signs * 3)[:119] for k in range(400)))
put("colour.txt", "\r\n".join("".join((f"{E}[38;5;{17 + (x // 6 + r) % 200}m" if x % 6 == 0 else "") + chr(97 + (x * 7 + r * 3) % 26) for x in range(119)) for r in range(400)))

# Pictures: a plot as matplotlib makes it, and one with noise, the worst for sixels and PNG.
plt.style.use("dark_background")
fig, ax = plt.subplots(1, 2, figsize=(8.64, 3.8), dpi=100)
t = np.linspace(0, 10, 500)
for k in range(5):
    ax[0].plot(t, np.sin(t + k / 2) * np.exp(-t / (4 + k)), label=f"k = {k}")
ax[0].legend()
ax[0].set_title("damped waves")
y, x = np.mgrid[-2:2:300j, -2:2:300j]
ax[1].imshow(np.sin(3 * x) * np.cos(3 * y) * np.exp(-(x**2 + y**2) / 3), cmap="magma")
ax[1].set_title("a surface")
fig.tight_layout()
fig.savefig(f"{out}/plot.png")
subprocess.run([magick, "-size", "864x380", "-seed", "7", "plasma:fractal", "-attenuate", "0.4", "+noise", "Gaussian", "-depth", "8", f"{out}/noise.png"], check=True)


def sixel(name):
    b = subprocess.run([magick, f"{out}/{name}.png", "-colors", "255", "sixel:-"], check=True, capture_output=True).stdout
    assert b[:2] == b"\x1bP", b[:40]
    return b


def kitty(name):
    d = base64.standard_b64encode(open(f"{out}/{name}.png", "rb").read())
    parts = [d[i:i + 4096] for i in range(0, len(d), 4096)]
    return b"".join(b"\x1b_G" + (b"a=T,f=100,q=2," if i == 0 else b"") + b"m=%d;" % (i < len(parts) - 1) + p + b"\x1b\\" for i, p in enumerate(parts))


ps = b"\x1b[32mPS>\x1b[0m "
for kind, f in (("sixel", sixel), ("kitty", kitty)):
    for name in ("plot", "noise"):
        s = f(name)
        put(f"{name}.{kind}", s)
        shown = ps + b"python plot.py\r\n" + s + b"\r\n" + ps + b"echo the text goes on below\r\nthe text goes on below\r\n" + ps
        put(f"{name}-{kind}.txt", b"".join(b"line %d of the text above the picture\r\n" % i for i in range(60)) + shown + b"\r\n" + b"".join(b"line %d of the text below it\r\n" % i for i in range(60)))
        put(f"{name}-{kind}-end.txt", b"a line above the picture\r\n" + shown)
        put(f"{name}-{kind}-20.txt", (s + b"\r\n") * 20 + ps)
for f in sorted(os.listdir(out)):
    print(f, os.path.getsize(f"{out}/{f}"))
