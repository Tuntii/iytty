<h1 align="center">iytty</h1>

<p align="center">
  A small, fast terminal for Windows, written only in <a href="https://github.com/iyilang/iyi">iyi</a>.<br>
  The name is iyi + tty.
</p>

<p align="center">
  <a href="https://github.com/Tuntii/iytty/releases/latest"><img src="https://img.shields.io/github/v/release/Tuntii/iytty" alt="Latest release"></a>
  <a href="https://github.com/Tuntii/iytty/actions/workflows/ci.yml"><img src="https://github.com/Tuntii/iytty/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Tuntii/iytty" alt="License: Apache-2.0"></a>
  <img src="https://img.shields.io/badge/iyi-0.22-blue" alt="iyi 0.22">
  <img src="https://img.shields.io/badge/platform-Windows-lightgrey" alt="Platform: Windows">
</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="#use">Use</a> ·
  <a href="#build">Build</a> ·
  <a href="#the-console">The console</a> ·
  <a href="#measured">Measured</a> ·
  <a href="#limits">Limits</a>
</p>

<p align="center">
  <img src="assets/demo.gif" width="860" alt="iytty printing colours, scripts and emoji; its lines wrapping anew as the window narrows and widens; vim scrolled by the wheel and clicked; a file of 50,000 lines printed in under half a second and scrolled back">
</p>

One window, one shell, nothing to set up: a single file of 0.6 MB that needs nothing but
Windows. There are no tabs, panes, settings, plugins or ligatures.

- **Resizing keeps your text.** Lines wrap anew, those in the scrollback too, the cursor
  stays at its character, and a taller window shows more of what scrolled away. 10,000 lines
  take 7 to 25 ms.
- **It is the console.** Programs talk to iytty itself; Windows' own console, `conhost.exe`,
  does not run. So everything here works the same on Windows 10.
- **Full-screen programs work.** vim gets the mouse and scrolls by wheel; hold Shift to
  select text instead.
- **Fast.** `cat` prints 4 MB in 0.11 s, where Windows 10's console takes 0.65 s. A full
  120x30 frame takes 1.3 ms to draw.
- **Colours and Unicode.** 16, 256 and 24-bit colours; bold, dim, italic, underline, strike
  and inverse; two-cell characters and colour emoji.
- **One language.** There is no C here: iyi calls the console driver, Direct2D and
  DirectWrite itself.
  The core knows no operating system, so its tests run on Linux as well.

## Install

Download [iytty.exe](https://github.com/Tuntii/iytty/releases/latest/download/iytty.exe) and
run it. There is nothing to install and nothing else to download. The program is not signed,
so Windows may ask before it runs it the first time.

## Use

`iytty` runs PowerShell. `iytty vim notes.txt` runs that instead.

| | |
|---|---|
| Select | drag; double click for a word, and drag on for more of them |
| Copy | Ctrl+Shift+C, or right click with a selection |
| Paste | Ctrl+Shift+V, or right click without one |
| Scroll | wheel, Shift+PageUp, Shift+PageDown |
| Font size | Ctrl and + or -; Ctrl+0 for the first size |

A word ends at blanks, quotes, brackets and `` ` , ; | ``, so a path, an address or `file.c:12`
is one.

Every other key goes to the program, Ctrl+C and Ctrl+V too. Shift+Enter is not Enter
to a program that reads keys, as PowerShell does, or that asks for whole keys (mode 9001).

A program that asks for the mouse gets its clicks, drags and wheel; with Shift held they
stay iytty's, as in the table. On the alternate screen of a program that does not ask, the
wheel sends arrow keys, three a notch.

At `cmd`'s prompt, F7 lists the lines typed before: the arrow keys choose one, Enter runs it,
Left or Right takes it to change it, Esc closes the list. `doskey` macros work.

Programs may size the window (`mode con cols=100 lines=40`, or `CSI 8 t`), change its colours
(OSC 4 and 10 to 12) and put text on the clipboard (OSC 52), from the far end of `ssh` too.
None can read the clipboard.

## The console

Windows programs do not write to a terminal. They call functions such as `WriteConsoleW` and
`ReadConsoleInputW`, and a driver hands each call to a console, a program that keeps the
screen, the line being typed and the history, and answers. Other terminals start Windows' own
console for that and see only what it passes on.

iytty answers the calls itself. It talks to the driver, holds the screen the programs read and
write, edits the line for those that ask for whole lines (`cmd`, Python), and tells them about
keys, the mouse, Ctrl+C and the window's size. A program's output reaches the screen in one
step.

Microsoft does not document the driver's messages, but the source of its own console, which is
open, has them: [microsoft/terminal](https://github.com/microsoft/terminal). A future Windows
could change them. The tests run real programs on Windows Server 2022 and 2025 for every
change, and were run on Windows 10 (19045). On Windows 11 (arm64) only the console has been
tried, not the window.

Compared with Windows Server 2025's own console, on that Windows:

- A program asks 422 things of each: calls, sequences, keys. 297 answers are the same; half
  of the others are about sequences. Windows Server 2022's own console answers 108 of them
  differently from 2025's.
- 38 programs get the same keys in each, among them `cmd`, PowerShell, vim, Far, lazygit and
  Claude Code. Of 133 screens 116 are the same. The others show a clock, the name of a folder
  or of the terminal, a moment earlier or later, where a hidden cursor is, an icon of another
  width (yazi), or colours that iytty tells a program and that console does not (`edit`).

## Build

On Windows, with [iyi](https://github.com/iyilang/iyi) 0.22 and the MSVC build tools:

    iyi build --release iytty.iyi -o iytty.exe

On Linux, this writes `iytty.obj` and prints the command that links it on Windows:

    iyi build --release --cross-compile --target x86_64-windows-msvc iytty.iyi -o iytty

Releases are built the first way, by [CI](.github/workflows/ci.yml); the numbers below are
from a program built the second way.

`iyi test test` runs the tests. The core's run anywhere; `test/host_test.iyi` runs `cmd`,
PowerShell, Git Bash, vim and Python on iytty's console and does nothing outside Windows.

## Parts

- `iytty/`: the core, which knows no operating system. `console.iyi` answers the programs'
  calls, `line.iyi` edits the line being typed, `input.iyi` queues keys and the mouse,
  `codepage.iyi` turns text to and from UTF-8. `term.iyi` reads the escape sequences,
  `screen.iyi` is the grid, `clusters.iyi` has the characters too long for one cell,
  `scrollback.iyi` is the packed history, `reflow.iyi` wraps rows to another width,
  `width.iyi` has the width of each character, `keys.iyi` what keys send, `palette.iyi` the
  colours, `command.iyi` finds what to run.
- `iytty/win/`: `driver.iyi` exchanges messages with the console driver, `host.iyi` starts the
  shell and hands its calls to the core, `renderer.iyi` draws with Direct2D and DirectWrite,
  `window.iyi` is the window and its one thread.

## Measured

The core, on a Linux server limited to 3 CPUs, 120x30, best of five (`bench/core.iyi`):

| output | MB/s | scrollback, KB per 1000 lines |
|---|---:|---:|
| log, plain ASCII | 231 | 78 |
| log, 256 colours | 106 | 344 |
| a 24-bit colour per character | 127 | 772 |
| Turkish | 93 | 98 |
| Chinese, Japanese, Korean | 78 | |
| a full-screen program | 147 | |

Resizing with 10,000 lines of scrollback, between 120 and 80 columns, on the same server,
best of ten:

| scrollback | time |
|---|---:|
| log, plain ASCII | 7.2 ms |
| log, 256 colours | 14.7 ms |
| a 24-bit colour per character | 24.5 ms |
| Turkish | 8.5 ms |

The rest on a Windows 10 PC (19045), below normal priority.

A file of 4 MB and 50,000 lines, middle of three runs, as `time` in Git Bash tells it:

| | in iytty | in Windows 10's console, minimised |
|---|---:|---:|
| `cat` (Git for Windows) | 0.11 s | 0.65 s |
| `type` | 2.74 s | 3.36 s |

`cmd` makes several calls for each line that `type` prints. Without the window
(`bench/console.iyi`) `type` takes 2.37 s, 0.85 s of it in iytty; `cat` keeps iytty busy for
31 ms.

A frame (`bench/render.iyi`, `bench/kilim_grid.iyi`), dense text in many colours:

| window | every row | one row | every row on kilim's canvas |
|---|---:|---:|---:|
| 120x30 | 1.3 ms | 0.35 ms | 6.2 ms |
| 210x55 | 7.8 ms | 0.39 ms | 24.4 ms |

While output keeps coming, a frame follows the last one after 17 ms (the median of 240, a
line printed every 2 ms).

Idle, iytty used no measurable CPU in three seconds. It holds 95 MB of private memory and has
35 MB in RAM; Direct2D without the graphics card would need 52 MB, but a full frame then takes
5.9 ms and 24.6 ms.

## Why not kilim's widgets

iytty uses [kilim](https://github.com/tuntii/kilim) for its Win32 and COM bindings only.
Its canvas (0.14) has one font, which is not monospaced: `i` is 3.9 wide and `W` 14.0. A
grid therefore needs a text call per character, and a frame costs three to five times as
much, as above.

## Limits

- When the window grows, rows come back from the scrollback only to a full screen, and not
  while the view is scrolled back or `cmd` edits a line that takes several rows. The
  alternate screen is not wrapped anew; its program redraws it.
- Blanks at the end of a line, coloured ones too, are not wrapped but cut.
- Emoji joined from several are drawn one by one; copied, they are whole. A character takes
  eight marks at most, and a program that reads the screen back gets it without those that
  do not combine with it.
- Programs get no mouse events while the view is scrolled back.
- The buffer is as large as the window: a program that asks for more rows is told it has them,
  and one that asks for more columns gets a wider window. A window that fills the display keeps
  its size.
- Escape sequences work for programs that did not ask for them too, where Windows prints them.
- Blinking and overlined text, links, rectangles, margins at the sides and images are not
  there.
- A program that sets the console's font is told it worked, and nothing changes.
- Git Bash drops the first key typed after a resize, 17 times in 20 here. iytty hands it the
  key; it does the same with no terminal involved.
- Git for Windows' `cat` (its runtime 3.6.5) leaves out a character every 32 KB, in Windows'
  own console too.
- There is no selection of a line by triple click and no scroll bar.
- The font is Cascadia Mono, or Consolas where that is missing. Its size is 12 points again
  the next time iytty starts.

## License

[Apache-2.0](LICENSE), like iyi and kilim.
