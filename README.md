<p align="center">
  <img src="assets/logo.svg" width="128" alt="">
</p>

<h1 align="center">iytty</h1>

<p align="center">
  A small, fast terminal for Windows, written only in <a href="https://github.com/iyilang/iyi">iyi</a>.<br>
  The name is iyi + tty.
</p>

<p align="center">
  <a href="https://github.com/Tuntii/iytty/releases/latest"><img src="https://img.shields.io/github/v/release/Tuntii/iytty" alt="Latest release"></a>
  <a href="https://github.com/Tuntii/iytty/actions/workflows/ci.yml"><img src="https://github.com/Tuntii/iytty/actions/workflows/ci.yml/badge.svg?branch=main" alt="CI"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Tuntii/iytty" alt="License: Apache-2.0"></a>
  <img src="https://img.shields.io/badge/iyi-0.23-blue" alt="iyi 0.23">
  <img src="https://img.shields.io/badge/platform-Windows-lightgrey" alt="Platform: Windows">
</p>

<p align="center">
  <a href="https://iyitty.tuntii.com">Website</a> ·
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

Tabs, panes, and nothing that must be set up: a single file of 1.5 MB that needs nothing but
Windows. There are no plugins.

- **Resizing keeps your text.** Lines wrap anew, those in the scrollback too, the cursor
  stays at its character, and a taller window shows more of what scrolled away. 10,000 lines
  take 0.1 to 6 ms.
- **It tells how things go.** The heart in the title bar has a face for a shell that waits,
  one for a command that runs and one for a command that failed. A tab behind gets a small
  heart when its command is done, and a broken one when it failed. It beats, hops and shakes its
  head, or keeps still if you prefer.
- **It is the console.** Programs talk to iytty itself; Windows' own console, `conhost.exe`,
  does not run. So everything here works the same on Windows 10.
- **Full-screen programs work.** vim gets the mouse and scrolls by wheel; hold Shift to
  select text instead.
- **Fast.** `cat` prints 4 MB in 0.07 s, where Windows' own console takes 1.2 s. In `cmd` a
  letter is in the window 0.1 ms after its key.
- **Colours and Unicode.** 16, 256 and 24-bit colours; bold, dim, italic, strike,
  inverse and blinking; lines under the text of five kinds and any colour, and over it; two-cell
  characters and colour emoji.
- **Pictures.** Programs draw them in the window, as sixels: chafa, yazi, `lsix` and ImageMagick,
  those in WSL too. There is nothing to turn on.
- **Ligatures.** With a font that has them, as Cascadia Code, Fira Code or JetBrains Mono, `=>`
  and `!=` are drawn as one sign. The font iytty takes by itself, Cascadia Mono, has none.
- **Yours.** Colours, 13 themes and your own, a clear or blurred background, the font, the
  cursor, the keys: on a settings screen or in one text file, and iytty changes at once.
- **It can be heard.** A screen reader gets the text, what programs write, the tabs, questions
  and the settings, and says no letter of a password. Tried with NVDA.
- **One language.** There is no C here: iyi calls the console driver, Direct2D and
  DirectWrite itself.
  The core knows no operating system, so its tests run on Linux and macOS as well.

## Install

Download [iytty.exe](https://github.com/Tuntii/iytty/releases/latest/download/iytty.exe) and
run it. There is nothing to install and nothing else to download; it needs Windows 10 or 11,
64-bit. The program is not signed, so Windows may ask before it runs it the first time: choose
*More info*, then *Run anyway*.

Keep the file where you like, and pin it to the taskbar or to Start. iytty updates itself: once a
day it looks on GitHub for a new version and puts it in the place of the old one, for the next
window you open. What is open goes on. It sends nothing about you, and with `updates = off` in the
settings it connects to nothing; `iytty --update` then gets the newest when you want it. In a
folder that only an administrator can write into, it only says that there is a new one.

To remove iytty, delete the file, and the folder `%APPDATA%\iytty` with your settings.

If something does not work, [docs/help.md](docs/help.md) may have it.

## Use

`iytty` runs PowerShell, or the shell in your settings. `iytty --wsl` opens your default Linux
distribution (or `iytty --wsl Debian` for a specific one), `iytty vim notes.txt` runs that instead,
`iytty --version` says which iytty it is, `iytty --update` gets the newest, and `iytty --help` lists
these. A program without a folder in its name is looked for in Windows' own folders and in `PATH`;
one in the folder you are in needs `.\` before it, as in PowerShell.

| | |
|---|---|
| New tab | Ctrl+Shift+T, or the +: your shell, or the same distribution beside a WSL tab, in the folder of the tab in front |
| New tab with another shell | the arrow next to the +: PowerShell, Command Prompt, Git Bash and each Linux distribution (WSL), those that are installed. Click one, or press its number, or Enter on it; with Shift it opens in a pane |
| New WSL tab | Ctrl+Shift+L, or the middle button on the +; Ctrl+Shift+P or right click on the + to choose a distribution |
| Split with WSL | Alt+Shift+L, or Shift+Enter in the WSL chooser |
| Close a tab | its ×, or the middle button, or Ctrl+Shift+W in its only pane; the last one closes the window. If a program runs there, iytty asks first: Enter closes, Esc does not |
| Another tab | Ctrl+Tab, Ctrl+Shift+Tab; the left Ctrl and Alt with 1 to 8, and 9 for the last |
| Move a tab | drag it to its new place |
| Another pane | Alt+Shift+D where there is more room; Alt+Shift and + to the right, - below |
| Go to a pane | Alt and the arrow keys, or click it |
| Size a pane | Alt+Shift and the arrow keys, or drag its edge |
| Close a pane | Ctrl+Shift+W, or end its shell |
| Select | drag; double click for a word, three times for a line, and drag on for more of them |
| Open a link | Ctrl and click |
| Copy | Ctrl+C or Ctrl+Shift+C, or right click with a selection. With nothing selected Ctrl+C ends the program, as ever; to have it always do that: `key-copy = ctrl+shift+c` |
| Paste | Ctrl+Shift+V, or right click without one. Several lines are shown first, as a shell runs each: Enter pastes, Esc does not |
| Scroll | wheel, Shift+PageUp, Shift+PageDown, or drag the thin bar that is there meanwhile |
| Go to a command | Ctrl+Shift+PageUp to the one before what you see, Ctrl+Shift+PageDown to the next |
| Find | Ctrl+Shift+F, then type: Enter or the up arrow goes back to older ones, Shift+Enter or the down arrow on to newer ones, Esc is the end |
| Font size | Ctrl and + or -; Ctrl+0 for the first size |
| Settings | Ctrl+, opens the screen for them, and once more the file; [docs/settings.md](docs/settings.md) explains each, [docs/stable.md](docs/stable.md) says what stays as it is |

All of these keys can be [changed](docs/settings.md#keys).

A word ends at blanks, quotes, brackets and `` ` , ; | ``, so a path, an address or `file.c:12`
is one. A line is all of it, however many rows it takes.

With Ctrl held, a link under the mouse is underlined: an `http` or `https` address in the text,
over the ends of rows too, or what a program made a link (OSC 8). If that says something else
than where it leads, iytty shows the address. It opens in your browser; anything but the web,
such as a file, is no link.

Every other key goes to the program, Ctrl+V too; with only one tab or pane, those
for another one as well. Shift+Enter is not Enter to a program that
reads keys, as PowerShell does, or that asks for whole keys: with
[kitty's keyboard protocol](https://sw.kovidgoyal.net/kitty/keyboard-protocol/), all five parts
of it, inside of `wsl` and `ssh` too, or with mode 9001.

A program that asks for the mouse gets its clicks, drags and wheel; with Shift held they
stay iytty's, as in the table: a link opens with Ctrl, Shift and click there. On the alternate
screen of a program that does not ask, the wheel sends arrow keys, three a notch.

At `cmd`'s prompt, F7 lists the lines typed before: the arrow keys choose one, Enter runs it,
Left or Right takes it to change it, Esc closes the list. `doskey` macros work.

Programs may size the window (`mode con cols=100 lines=40`, or `CSI 8 t`), change its colours
(OSC 4 and 10 to 12) and put text on the clipboard (OSC 52), from the far end of `ssh` too.
None can read the clipboard. One that tells how far it is (OSC 9;4), as `winget` does, fills iytty's
button in the taskbar. One that has something to tell (OSC 9 and 777) gets one
of Windows' notifications if you are elsewhere. One may also change the mouse's shape over its
pane (OSC 22), by the names of CSS or of X, get the mouse in pixels (mode 1016) and reverse the
screen's colours (mode 5).

If iytty itself goes wrong it says so, and leaves what it was in `%APPDATA%\iytty\crash.txt`:
of help in an [issue](https://github.com/Tuntii/iytty/issues). There is no text of yours in it
but what a message of iytty's may quote. Nothing is sent anywhere.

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
could change them. So the tests run real programs on Windows Server 2022 and 2025 for every
change, and once a week on GitHub's newest server and its Windows 11, which is for arm64; they
were run on Windows 10 (19045) and Windows 11 (26300) too. Where the driver is another than
iytty knows, it says so, with the version of Windows and where to tell of it.

Compared with Windows Server 2025's own console, on that Windows:

- A program asks 422 things of each: calls, sequences, keys. 297 answers are the same; half
  of the others are about sequences. Windows Server 2022's own console answers 108 of them
  differently from 2025's.
- 38 programs get the same keys in each, among them `cmd`, PowerShell, vim, Far, lazygit and
  Claude Code. Of 133 screens 116 are the same. The others show a clock, the name of a folder
  or of the terminal, a moment earlier or later, where a hidden cursor is, an icon of another
  width (yazi), or colours that iytty tells a program and that console does not (`edit`).

## Build

On Windows, with [iyi](https://github.com/iyilang/iyi) 0.23 and the MSVC build tools:

    iyi build --release iytty.iyi -o iytty.exe

On Linux, this writes `iytty.obj` and prints the command that links it on Windows:

    iyi build --release --cross-compile --target x86_64-windows-msvc iytty.iyi -o iytty

That command also names `iytty/win/iytty.res`, the icon, where it is on Linux.

Releases are built the first way, by [CI](.github/workflows/ci.yml), and so was the program
that the numbers below are from.

`iyi test test` runs the tests. The core's run anywhere; `test/host_test.iyi` runs `cmd`,
PowerShell, Git Bash, vim and Python on iytty's console and does nothing outside Windows.

## Parts

- `iytty/`: the core, which knows no operating system.
  - Programs: `console.iyi` answers their calls, `line.iyi` edits the line being typed, `macros.iyi`
    has the macros of `doskey`, `input.iyi` queues keys and the mouse, `keys.iyi` has what keys
    send, and `kitty.iyi` what they send by kitty's protocol. `codepage.iyi` turns text to and from
    UTF-8, and `utf8.iyi` reads that.
  - Text: `term.iyi` reads the escape sequences, `screen.iyi` is the grid and `cell.iyi` one cell of
    it, `clusters.iyi` has the characters too long for one, `width.iyi` the width of each.
    `scrollback.iyi` is the packed history, `reflow.iyi` wraps rows to another width, `links.iyi`
    finds addresses, `find.iyi` looks for text and is the box for that, `reader.iyi` goes through
    the text as a screen reader does.
  - Looks: `palette.iyi` has the colours, `themes.iyi` those of the themes, `ink.iyi` puts letters
    on them. `shapes.iyi` draws round things, the heart too, `mood.iyi` knows its face and
    `motion.iyi` how it moves.
  - The window's parts: `bar.iyi` is the title bar, `panes.iyi` how a tab is divided, `scroll.iyi`
    knows how far down a scroll bar is, `question.iyi` is the box in which iytty asks, `picker.iyi`
    the menu of shells and the WSL chooser, `field.iyi` a line one types in. `things.iyi` lists for
    a screen reader what is there besides the text.
  - Settings: `settings.iyi` reads the file, `edit.iyi` changes a line of it, `shortcuts.iyi` has
    iytty's own keys, `options.iyi` lists the settings by pages, `page.iyi` is the screen for them.
  - What to run: `command.iyi` finds it and what to call it, `wsl.iyi` reads and makes the command
    lines of WSL and knows Linux folders.
  - Updates: `update.iyi` reads what a release says about itself.
- `iytty/win/`: Windows.
  - The console: `driver.iyi` exchanges messages with the console driver, `host.iyi` starts the
    shell and hands its calls to the core, `tabs.iyi` answers the shells of all panes by turns.
  - The window: `window.iyi` is the window and its one thread, `renderer.iyi` puts frames together
    in memory, `view.iyi` is what the frame has of one pane, `shadow.iyi` the window's shadow.
    `font.iyi` gets the letters from DirectWrite and emoji from Direct2D, `names.iyi` writes the
    names in the bar.
  - The rest of Windows: `store.iyi` finds the settings file, writes it and notices when it changes,
    `wsl.iyi` reads the installed distributions from the registry, `access.iyi` answers screen
    readers, `notice.iyi` shows notifications, `taskbar.iyi` fills the button in the taskbar,
    `version.iyi` says the version, `update.iyi` gets a new one, and `crash.iyi` what went wrong if
    iytty itself did.
  - `iytty.res` is `assets/iytty.ico` as the linker takes it, made by `rc iytty.rc`.

## Measured

### v0.8.0 next to Windows' own console

The released program and that console by turns, on GitHub's machines (AMD EPYC 9V45, four
threads, no graphics card), in December 2026; the middle of 40 starts and of seven files.

| Windows Server 2025 | iytty | its console |
|---|---:|---:|
| `cmd /c exit`, from start to end | 41 ms | 45 ms |
| `type` of 50,000 lines, 4 MB | 2.20 s | 2.90 s |
| private memory, idle | 46.1 MB | 2.3 MB |
| in RAM, with what is shared | 21.9 MB | 16.6 MB |

| Windows Server 2022 | iytty | its console |
|---|---:|---:|
| `cmd /c exit`, from start to end | 44 ms | 54 ms |
| `type` of 50,000 lines, 4 MB | 2.45 s | 4.64 s |
| private memory, idle | 45.7 MB | 7.0 MB |
| in RAM, with what is shared | 18.4 MB | 17.9 MB |

Memory is where iytty is behind. Neither used the processor while idle.

### The core next to Ghostty's

[Ghostty](https://ghostty.org) has no window for Windows to compare with, so this is its core
alone, built for Windows: that of its latest release, 1.4.0, and the newest one, `vt-1.1.0`. Both
run as Ghostty's own `terminal-stream` benchmark does, 120x80 and in reads of 64 KB, with the
scrollback and the joined emoji that its window has. 50 MB of each text by turns, the middle of
seven runs, in December 2026, after v0.21.0. The machine is one of GitHub's: Intel Xeon Platinum
8573C, four threads, Windows Server 2022.

| MB/s | iytty | Ghostty 1.4.0 | `vt-1.1.0` |
|---|---:|---:|---:|
| log, plain ASCII | 1620 | 370 | 597 |
| log, 256 colours | 411 | 93 | 172 |
| a 24-bit colour per character | 463 | 137 | 212 |
| Turkish | 933 | 282 | 396 |
| Chinese, Japanese, Korean | 797 | 219 | 285 |
| long lines that wrap | 1857 | 461 | 738 |
| underlines of all kinds | 350 | 160 | 258 |
| links (OSC 8) | 110 | 15 | 86 |
| a full-screen program | 245 | 170 | 218 |
| one that draws all anew | 399 | 197 | 274 |
| scrolling in a part of the screen | 770 | 534 | 763 |
| emoji of several characters | 248 | 48 | 129 |

Scrolling in a part of the screen is level with `vt-1.1.0`: 4% behind it on an AMD EPYC 9V45 with
Windows Server 2025, where the order is the same otherwise. With its own settings, next to no
scrollback and emoji not joined, Ghostty's benchmark is up to 1.6 times as fast, and still behind
in the rest.

10,000 lines of scrollback, after v0.15.0 on the same kind of machine: the time to go from 120 to
60 columns or back, and what 1000 lines take. Ghostty compresses them once the terminal is idle.

| | iytty | Ghostty 1.4.0 | iytty | Ghostty 1.4.0 | once idle |
|---|---:|---:|---:|---:|---:|
| log, plain ASCII | 0.64 ms | 31 ms | 83 KB | 972 KB | **32 KB** |
| log, 256 colours | 4.1 ms | 245 ms | 351 KB | 1118 KB | **186 KB** |
| a 24-bit colour per character | 5.8 ms | 764 ms | 780 KB | 3442 KB | **700 KB** |
| Turkish | 0.98 ms | 29 ms | 102 KB | 972 KB | **15 KB** |
| Chinese, Japanese, Korean | 0.09 ms | 54 ms | 76 KB | 972 KB | **16 KB** |
| links (OSC 8) | 0.09 ms | 1144 ms | 159 KB | 1885 KB | 326 KB |

`bench/ghostty.ps1` runs the speeds again and says how to build Ghostty's benchmark.

### v0.15.0 next to Windows Terminal

The released programs by turns, on GitHub's machines (AMD EPYC 7763, four threads, no graphics
card), in December 2026; the middle of 20 starts, 225 keys and 15 files, as the display shows it.

| Windows Server 2022 | iytty | Windows Terminal 1.25 |
|---|---:|---:|
| from the start to `cmd`'s prompt | 65 ms | 329 ms |
| `cmd /c exit`, from start to end | 53 ms | 247 ms |
| from a key to its letter on the display | 32 ms | 63 ms |
| `cat` of 50,000 lines, 4 MB | 90 ms | 144 ms |
| `type` of the same | 3.5 s | 6.2 s |
| private memory, idle | 45.9 MB | 19.0 MB |
| in RAM, with what is shared | 18.6 MB | 73.9 MB |
| processor, 10 idle seconds | 0 ms | 297 ms |

Windows Server 2025 on such a machine tells the same, with 92 and 380 ms to the prompt. v0.8.0 and
v0.9.0 were measured with them: nothing got slower since. A frame (`bench/render.iyi`) with dense
text in many colours takes 0.9 ms at 120x30 and 2.5 ms at 210x55, one row of it 0.02 ms.

### v0.6.0 on a PC

What follows was not measured again since v0.6.0. It is from an i5-14400F with Windows 11 (26300)
and a 1920x1080 display at 75 Hz.

A file of 4 MB and 50,000 lines, middle of seven runs, as `time` in Git Bash tells it:

| | in iytty | in Windows' own console |
|---|---:|---:|
| `cat` (Git for Windows) | 0.07 s | 1.16 s |
| `type` | 1.61 s | 4.56 s |

`cmd` makes several calls for each line that `type` prints, and waits for the answer to each:
without the window (`bench/console.iyi`) it still takes 1.5 s. A program that writes 64 KB at a
time gets 1.3 GB/s of plain ASCII through, and 0.23 GB/s in Windows Terminal 1.25.

While output keeps coming, iytty draws as many frames as the display shows, here 75 a second.
From a key to its letter in the window it takes 0.1 ms in `cmd` and 0.6 ms in PowerShell,
which writes its line anew for each key (the middle of 57 keys; 95% take less than 0.3 and
1.6 ms).

`iytty cmd /c exit` takes 60 ms from start to end, and 76 ms in Windows' own console.

Idle, iytty used no measurable CPU in five seconds. It holds 47 MB of private memory and has
20 MB in RAM.

## Why not kilim's widgets

iytty uses [kilim](https://github.com/tuntii/kilim) for its Win32 and COM bindings only.
Its canvas (0.14) has one font, which is not monospaced: `i` is 3.9 wide and `W` 14.0. A
grid therefore needs a text call per character, and a frame of 210x55 takes 24 ms
(`bench/kilim_grid.iyi`).

## Limits

- There are 100 panes at most, in all tabs. Panes cannot be moved to another tab.
- A program in a window with panes cannot size it.
- Before it closes a pane, a tab or the window, iytty asks if a program runs there. Of `ssh` it
  sees only `ssh` itself, and that counts as one.
- What runs inside of WSL iytty cannot see. A shell there may tell of its folder and its commands
  (OSC 7 and 133), and [a few
  lines](docs/help.md#wsl-tabs-do-not-show-the-linux-folder-or-the-heart) in `~/.bashrc` make `bash`
  do so. Without them the tab does not show the Linux folder, the heart stays as at the prompt, and
  iytty asks before it closes only while a program fills the screen.
- With WSL 1, `wsl` typed in the PowerShell or `cmd` of two tabs may show the second shell in the
  first tab. A tab or pane opened with WSL has its own.
- PowerShell does not tell Windows which folder it is in; iytty reads it off its usual prompt,
  `PS C:\Users>`. With another prompt its tab shows no folder, and a new tab opens where the
  shell was started, unless the prompt tells of it (OSC 9;9 or 7).
- Of a command that is part of the shell itself, such as `dir`, the heart does not know
  whether it failed.
- When the window grows, rows come back from the scrollback only to a full screen, and not
  while the view is scrolled back or `cmd` edits a line that takes several rows. The
  alternate screen is not wrapped anew; its program redraws it.
- Blanks at the end of a line, coloured ones too, are not wrapped but cut.
- An emoji made of several characters, such as a family, a flag or a skin tone, takes two cells,
  as in Windows Terminal and Ghostty. Programs that count its parts one by one, as PowerShell and
  `bash` do, put the cursor too far to the right while you edit a line with one in it; `cmd` shows
  the parts. A program can turn this off (mode 2027). Windows' emoji font has no flags of
  countries, only their letters.
- A character takes eight marks at most, and a program that reads the screen back gets it without
  those that do not combine with it.
- Programs get no mouse events while the view is scrolled back.
- What you are typing with a Chinese, Japanese or Korean input method is black on white until it
  is done: Windows draws it, at the cursor, not iytty.
- The buffer is as large as the window: a program that asks for more rows is told it has them,
  and one that asks for more columns gets a wider window. A window that fills the display keeps
  its size.
- Escape sequences work for programs that did not ask for them too, where Windows prints them.
- Rectangles are not there, and pictures only as sixels, not in the ways of kitty and iTerm2, and
  without colours by hue (HLS).
- A picture is cut where the window ends. A window made narrow cuts it too, and it stays cut in a
  wide one. The pictures of a window take 64 MB at most: then the oldest go, and leave their room
  empty.
- Only signs become ligatures, not letters and digits (`www`, `0xFF`), and only signs of one
  colour. One that the cursor is in is drawn as its letters.
- A program that sets the console's font is told it worked, and nothing changes.
- Git Bash drops the first key typed after a resize, 17 times in 20 here. iytty hands it the
  key; it does the same with no terminal involved.
- Git for Windows' `cat` (its runtime 3.6.5) leaves out a character every 32 KB, in Windows'
  own console too.
- An address that a program wrapped itself, as in a pane of `tmux`, ends where its row does,
  unless the program made it a link.
- What Ctrl and + or - changed is gone when iytty is closed; `font-size` in the settings
  stays.
- A screen reader is not told of colours. Narrator and JAWS were not tried.
- To screen readers the text is a `TermControl`, as that of Windows Terminal: by that name NVDA
  knows that letters which do not show are a password. A star is said with what comes after it.
- Behind a clear window, blur is Windows' own: on Windows 11 it may be a plain grey, when the
  window is not in front, on battery, or where transparency effects are off.

## License

[Apache-2.0](LICENSE), like iyi and kilim.

Working on a project of your own? Show it on [r/ForgeYourProject](https://www.reddit.com/r/ForgeYourProject).
