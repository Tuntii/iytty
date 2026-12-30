# Not to be merged. Draws one step each time a file asks for it.
import os, sys, time
os.system(''); sys.stdout.reconfigure(encoding='utf-8', newline='\n')
at = sys.argv[1]; n = 0
def w(s): sys.stdout.write(s); sys.stdout.flush()
def line(i):
    return f"\x1b[3{i%8}mline {i}\x1b[0m ŞĞÜÖÇgjpqyığ| 漢字 🎉🚀 \x1b[1mbold\x1b[0m \x1b[3mitalic fj\x1b[0m \x1b[4{i%8}m back \x1b[0m \x1b[4mşğjy\x1b[0m \x1b[4:3mcurly\x1b[0m \x1b[9mstrike\x1b[0m \x1b[53mover\x1b[0m " + "text " * (i % 5)
def lines(k):
    global n
    for _ in range(k): n += 1; w("\r\n" + line(n))
steps = [
    ("60 lines", lambda: lines(60)), ("one line", lambda: lines(1)), ("five lines", lambda: lines(5)), ("one by one", lambda: [(lines(1), time.sleep(.03)) for _ in range(12)]),
    ("a region up", lambda: w("\x1b7\x1b[5;18r\x1b[18;1H" + "\n" * 3 + line(901) + "\x1b[r\x1b8")), ("a region down", lambda: w("\x1b7\x1b[5;18r\x1b[5;1H\x1bM\x1bM" + line(902) + "\x1b[r\x1b8")),
    ("lines put in", lambda: w("\x1b7\x1b[8;1H\x1b[3L" + line(903) + "\x1b8")), ("lines taken out", lambda: w("\x1b7\x1b[4;1H\x1b[2M\x1b8")),
    ("SU", lambda: w("\x1b[3S")), ("SD", lambda: w("\x1b[2T")), ("characters put in and out", lambda: w("\x1b7\x1b[9;12H\x1b[5@\x1b[11;20H\x1b[4P\x1b8")),
    ("200 lines", lambda: lines(200)), ("the other screen", lambda: (w("\x1b[?1049h\x1b[H" + "\r\n".join(line(i) for i in range(20))), w("\x1b[2;10r\x1b[10;1H\n\n\x1b[r\x1b[20;1H"))), ("and back", lambda: w("\x1b[?1049l")),
]
for i, (name, do) in enumerate(steps):
    while not os.path.exists(f"{at}\\go{i}"): time.sleep(.02)
    do(); time.sleep(.05); open(f"{at}\\done{i}", "w").write(name)
i = len(steps)
while True:  # then a few lines for each further one
    while not os.path.exists(f"{at}\\go{i}"): time.sleep(.02)
    lines(3); time.sleep(.05); open(f"{at}\\done{i}", "w").write("three lines"); i += 1
