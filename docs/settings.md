# Settings

iytty needs no settings. To change something, press **Ctrl+,** (Ctrl and the comma): the
[settings screen](#the-settings-screen) opens as a tab. All it does is change lines of the file
`%APPDATA%\iytty\settings.txt`, which you can write yourself just as well: Ctrl+, once more opens
it in your text editor. The first time, iytty makes it, with every setting in it and what that is
now.

Each line is a setting:

    # A line that begins with # is a comment.
    theme = nord
    font = JetBrains Mono, Consolas
    font-size = 11.5
    background-opacity = 0.9

**Save the file and iytty changes at once**, in every window; nothing has to be started again.

A line that iytty cannot use changes nothing: what it would have set stays as it is without the
file, and the bottom of the window says what is wrong and where, for example
`settings.txt, line 4: font-size wants a number from 6 to 72, not "abc"`. The next key takes
the message away. If a setting is there twice, the last one counts. A comment needs a line of
its own.

## The settings screen

Every setting of this page is there. What you change is seen at once and is in the file as soon as
you let go of the key or the mouse button.

- A **red dot** marks what is another than it would be without the file. **reset** next to it takes
  its lines out of the file, so that it is so again. The numbers in the list on the left say how
  many of these a page has.
- **Undo** at the bottom, or Ctrl+Z, takes back the last change, and then the one before, up to a
  hundred, until you close the tab.
- Next to it is the line as it is in the file.

The mouse does all of it, and so do the keys:

| | |
|---|---|
| ↑ ↓ | In the list on the left: another page. To the right of it: another setting. |
| → or Enter | From the list to the settings of the page. |
| ← → | Changes what you are at: the one before or after, less or more, off or on. |
| Enter or Space | Changes it, or lets you type it: a number, a colour, a font, a program. Enter again sets it, Esc leaves it as it was. |
| Tab, Shift+Tab | The next setting and the one before. |
| Del or Backspace | Resets it. |
| Ctrl+Z | Undo. |
| Esc | Back to the list, and from there it closes the screen. |

To change **keys**, press Enter there and then the new ones. If another action of yours has them,
it says so and waits for others. Backspace means none, Esc leaves them as they were.

Your file stays yours: comments, the order of the lines, blank lines and lines that iytty does not
know stay as they are. A setting that has a line is changed in it; one that has none gets a line
below the comment that says what it is, or at the end. iytty writes all of the file beside the old
one first and then puts it in its place, so that it is never there by half. If somebody else
changed the file meanwhile, undo touches the one setting alone. If the file cannot be written, the
screen says so and nothing changes.

## Colours

| setting | without the file | |
|---|---|---|
| `theme` | `iytty` | All colours at once: one of those below, or [your own](#a-theme-of-your-own). |
| `background` | the theme's | |
| `foreground` | the theme's | Text for which a program chose no colour. |
| `cursor-color` | the theme's | |
| `cursor-text-color` | `none` | The character under a block cursor. `none`: it takes the colour of its background. |
| `selection-background` | the theme's | |
| `selection-foreground` | `none` | Selected text. `none`: it keeps its colour. |
| `find-background` | the theme's | Behind what is [found](#finding-text). The one you are at looks as if it were selected. |
| `color0` to `color15` | the theme's | The sixteen colours programs choose from: black, red, green, yellow, blue, magenta, cyan, white, and the same eight bright. |

A colour is written as `#rrggbb`, or `#rgb` for short. One that you set goes before the theme's,
wherever its line is.

A program may change colours for itself (OSC 4 and 10 to 12). Those stay until it resets them,
whatever the file says.

The themes that come with iytty:

- dark: `iytty`, `catppuccin-mocha`, `dracula`, `gruvbox-dark`, `nord`, `one-half-dark`,
  `solarized-dark`, `tokyo-night`
- light: `iytty-light`, `catppuccin-latte`, `gruvbox-light`, `one-half-light`,
  `solarized-light`

<!-- themes: iytty catppuccin-mocha dracula gruvbox-dark nord one-half-dark solarized-dark tokyo-night iytty-light catppuccin-latte gruvbox-light one-half-light solarized-light -->

### A theme of your own

Put a file into the folder `themes` next to the settings, say
`%APPDATA%\iytty\themes\mine.txt`, and write `theme = mine`. It has the settings of the table
above, without `theme`, and those of [the bar](#title-bar-and-tabs). What it leaves out is as in the
theme `iytty`. A theme of yours goes before one of iytty's with the same name. It is read again when
you save it, too.

## Transparency

| setting | without the file | |
|---|---|---|
| `background-opacity` | `1` | From 0, clear, to 1. |
| `background-blur` | `off` | `on`: what is behind the window is blurred. It needs an opacity below 1. |

<!-- picture: clear | `background-opacity = 0.6` and `background-blur = on`, as on Windows 10 -->

Only the background is clear. Text, the cursor, the selection and backgrounds that a program
sets stay opaque, so text is as easy to read as before. The settings screen is clear only in its
title bar.

With an opacity below 1, letters are smoothed in grey: ClearType, which smooths in colours,
needs to know what is behind a letter. Drawing takes as long as before.

The blur is Windows' own and not the same everywhere. Windows 10 blurs what is behind. Windows
11 (22H2 and later) uses its "acrylic", which is stronger and becomes a plain grey when the window
is not in front, when a laptop saves power, or where transparency effects are off in Windows'
settings.

## Text

| setting | without the file | |
|---|---|---|
| `font` | `Cascadia Mono, Consolas` | The first of these that is installed. It should be monospaced: every character gets the same width. |
| `font-size` | `12` | In points, from 6 to 72; 10.5 works too. Letters are whole pixels high. |
| `font-weight` | `400` | From 100, thin, to 900. If the font does not have it, the nearest it has. |
| `font-weight-bold` | `700` | The same for bold text. |
| `font-ligatures` | `on` | Signs that the font has as one, as `=>` and `!=`, are drawn so. Cascadia Code, Fira Code and JetBrains Mono have some, Cascadia Mono and Consolas have none. `off`: each by itself. |
| `line-height` | `1` | Times what the font asks for, from 0.8 to 3. |

Ctrl and + or - change the size of one window until the settings change or it closes; Ctrl+0
takes it back to `font-size`.

## Cursor

| setting | without the file | |
|---|---|---|
| `cursor-shape` | `block` | `block`, `bar` or `underline`. A program may ask for another: vim does. |
| `cursor-blink` | `off` | `on`: as fast as Windows is set to. While you type, and in a window you are not in, it does not blink. |

## Title bar and tabs

The bar has the heart, the tabs or the name of the only one, and the window's buttons. Its
colours come from the theme: these are for those who want others.

| setting | without the file | |
|---|---|---|
| `title-background` | the theme's | |
| `title-foreground` | the theme's | The names of the tabs behind. |
| `tab-background` | the theme's | The tab in front. |
| `tab-foreground` | the theme's | |
| `window-border-color` | the theme's | The line around the window. |
| `title-bar` | `always` | `auto`: there is a bar only while there are two tabs or more. Without one, Alt+Space, then M and the arrow keys move the window, and Alt+F4 closes it. |
| `title-height` | `46` | From 24 to 100, in pixels of a display at 100%. |
| `title-font` | `Segoe UI` | |
| `title-font-size` | `9.75` | In points, from 6 to 32. |
| `tab-position` | `top` | `bottom`: they have a bar of their own below the text. |
| `window-radius` | `12` | How round the window's corners are, from 0 to 40, in pixels of a display at 100%. A window that fills the display or half of it has none. |
| `tab-radius` | `15` | The same for the tabs, from 0 to 40. |

A tab is called what its program calls itself. A shell at its prompt is called by its name and
the folder it is in.

### The heart

<!-- picture: heart-busy | The heart while a command runs -->

| setting | without the file | |
|---|---|---|
| `heart` | `on` | `off`: there is none in the bar. A tab behind still gets its small one. |
| `heart-color` | `#f0323c` | |
| `heart-idle` | `^_^` | Its face while the shell waits for a command. |
| `heart-busy` | `>_<` | Its face while a command runs, from 0.3 seconds on. |
| `heart-failed` | `T_T` | Its face after a command that failed, until the next one. |
| `heart-animation` | `on` | `off`: it keeps still. |

A face is an eye, a mouth and an eye, each one of these: `^ > < T _ - . o O x u n w = |`.
`heart-busy = off` and `heart-failed = off` leave that face out: the heart stays as at the
prompt.

The heart is alive: it blinks as its face changes, beats while a command runs, hops when one is
done that took 3 seconds or more, and shakes its head when one failed. Click it and it winks. The
beat becomes slower after 12 seconds, and slower still after a minute. At the prompt it keeps
still, and so it does while you are in another window: how a command went it tells once you are
back. Where animation effects are off in Windows' settings it never moves.

A tab behind gets a small heart when its command is done, and a broken one when it failed. It
is gone once you look at the tab.

Whether a command failed is known of programs that `cmd` and PowerShell start: they end with
another number than 0. What is part of the shell itself, such as `dir` or `Get-Item`, tells
nobody. A shell that marks its commands (OSC 133) tells it of all of them.

## Panes

<!-- picture: cards | `pane-style = card` -->

| setting | without the file | |
|---|---|---|
| `pane-style` | `line` | `line`: a thin line is between two panes. `card`: each pane is a card with round corners on the colour of the title bar, a lone one too. |
| `pane-unfocused-opacity` | `0.75` | How strong text is in the panes that keys do not go to, from 0.2 to 1. For cards it is `1` without the file: a line is around the one you are in. |
| `pane-padding-x` | `14` | Between a pane's edge and its text where another pane or a card's edge is, from 0 to 200, in pixels of a display at 100%. |
| `pane-padding-y` | `8` | The same above and below. |
| `pane-border-color` | the theme's | The line between two panes. |
| `pane-gap` | `8` | Between two cards, and around them, from 0 to 60. |
| `pane-radius` | `10` | How round cards are, from 0 to 40. |
| `pane-focused-border-color` | the theme's | The line around the card that keys go to. |

## Window

| setting | without the file | |
|---|---|---|
| `window-padding-x` | `16` | Between the text and the left and right side, from 0 to 200, in pixels of a display at 100%. |
| `window-padding-top` | `6` | The same above. |
| `window-padding-bottom` | `16` | The same below. It becomes more when no further line fits. |
| `window-columns` | `120` | How many characters wide a new window is, from 10 to 1000. |
| `window-rows` | `30` | How many lines high, from 2 to 500. |
| `scroll-bar` | `auto` | `auto`: a pane has a thin one at its right side while you scroll, and for a second after that or as long as the mouse is over it. It can be dragged, and a click beside it brings it there. `off`: never. |
| `scroll-bar-width` | `6` | From 2 to 30, in pixels of a display at 100%. |
| `scroll-bar-color` | the theme's | |

An open window keeps its size when the settings change. If the font or the space around it
changes, more or fewer characters fit.

## Shell

| setting | without the file | |
|---|---|---|
| `shell` | `powershell.exe -NoLogo` | What runs in the first tab, if iytty is not told what to run, and in each tab and pane after it. It may have arguments: `wsl.exe -d Debian`, `"C:\Program Files\Git\bin\bash.exe" -i -l`. One that is not in `PATH` needs its full path. If it does not start, PowerShell does. |
| `start-folder` | none | The folder shells start in; `~` is your own. iytty says so if there is no such folder, but does not look for one on another computer. Without it the first one starts where iytty does, and each other one in the folder of the pane you are in, as far as its shell tells. |
| `wsl-distro` | none | Which Linux distribution (WSL) to open when none is named, for `iytty --wsl` and the WSL keys; without it Windows' default one. |
| `wsl-start-folder` | none | Where a new WSL tab or pane begins when not continuing from another's folder, such as `~` or `/home/me`. Without it, it uses the pane's folder or `start-folder`. |
| `history` | `10000` | How many lines above the screen each pane keeps at least, from 0 to 1000000. The oldest go 64 KB at a time, so there are often some more. |
| `bell` | `flash` | What happens when a program rings the bell. `flash`: iytty flashes on the taskbar, unless it is in front. `sound`: Windows' own sound. `flash, sound` for both, or `off`. |
| `notifications` | `on` | A program can tell you something (OSC 9, OSC 777), for example that a long build is done, from the far end of `ssh` too. iytty shows it as one of Windows' notifications, unless you are in that pane; a click on it takes you there. `off`: it shows none. |
| `confirm-close` | `on` | Before a pane, a tab or the window closes, iytty asks if a program would be cut off by that: one that a shell started, a command of the shell's own that takes long, or what iytty was told to run if that is no shell. A shell at its prompt closes at once. `off`: everything does. |
| `confirm-paste` | `on` | Before several lines are pasted, iytty shows them and asks: the program takes the end of each for Enter, so a shell runs them. It does not ask where the program that reads the keys can tell a paste from typing (bracketed paste), as vim and bash do. A single line is pasted without its end, so it runs when you press Enter. `off`: it never asks, and pastes all there is. |
| `updates` | `on` | Once a day iytty looks on GitHub for a new version. If there is one, it downloads it, checks that all of it came and puts it where `iytty.exe` is. What is open goes on as it is; the next window you open is the new one, and the bottom of this one says so. `off`: iytty never connects to anything; `iytty --update` still gets the newest when you want it. |

`shell`, `start-folder`, `wsl-distro` and `wsl-start-folder` are for the next tab or pane; the rest
is for open ones too.

## Keys

| setting | without the file | |
|---|---|---|
| `key-copy` | `ctrl+shift+c, ctrl+c` | Copy what is selected. With nothing selected Ctrl+C goes to the program, as ever. |
| `key-paste` | `ctrl+shift+v` | Paste. |
| `key-new-tab` | `ctrl+shift+t` | Another tab. |
| `key-close-pane` | `ctrl+shift+w` | Close the pane you are in, and with the last one its tab. |
| `key-next-tab` | `ctrl+tab` | Go to the next tab, |
| `key-previous-tab` | `ctrl+shift+tab` | and to the one before. |
| `key-tab-1` | `ctrl+alt+1` | Go to a tab by its number, |
| `key-tab-2` | `ctrl+alt+2` | |
| `key-tab-3` | `ctrl+alt+3` | |
| `key-tab-4` | `ctrl+alt+4` | |
| `key-tab-5` | `ctrl+alt+5` | |
| `key-tab-6` | `ctrl+alt+6` | |
| `key-tab-7` | `ctrl+alt+7` | |
| `key-tab-8` | `ctrl+alt+8` | |
| `key-last-tab` | `ctrl+alt+9` | and to the last one. |
| `key-split` | `alt+shift+d` | Another pane, where there is more room, |
| `key-split-right` | `alt+shift+plus` | to the right, |
| `key-split-down` | `alt+shift+minus` | or below. |
| `key-pane-left` | `alt+left` | Go to the pane on that side. |
| `key-pane-right` | `alt+right` | |
| `key-pane-up` | `alt+up` | |
| `key-pane-down` | `alt+down` | |
| `key-resize-left` | `alt+shift+left` | Move an edge of the pane. |
| `key-resize-right` | `alt+shift+right` | |
| `key-resize-up` | `alt+shift+up` | |
| `key-resize-down` | `alt+shift+down` | |
| `key-scroll-page-up` | `shift+pageup` | Back a screen, |
| `key-scroll-page-down` | `shift+pagedown` | and forward. |
| `key-last-prompt` | `ctrl+shift+pageup` | To the command before what you see, |
| `key-next-prompt` | `ctrl+shift+pagedown` | and to the one after. |
| `key-find` | `ctrl+shift+f` | [Find](#finding-text) text. |
| `key-font-larger` | `ctrl+plus` | Larger text, |
| `key-font-smaller` | `ctrl+minus` | smaller text, |
| `key-font-reset` | `ctrl+0` | and as it was. |
| `key-settings` | `ctrl+comma` | Open [the settings screen](#the-settings-screen), and from there the file. |
| `key-wsl-tab` | `ctrl+shift+l` | Open a new WSL tab. |
| `key-wsl-split` | `alt+shift+l` | Split the pane with WSL. |
| `key-wsl-pick` | `ctrl+shift+p` | Choose a WSL distribution to open in a tab or split pane. |

### Finding text

<!-- picture: find | The box, and what it found -->

Ctrl+Shift+F opens a box in the corner of the pane you are in. What you type there is looked for
in all its lines, those above the screen too, from the newest back:

- Enter or the up arrow goes on to older ones, Shift+Enter or the down arrow back to newer ones.
  After the last one comes the first.
- Large and small letters are the same, and ı and i are two letters: `ışık` finds IŞIK, `istanbul`
  finds İSTANBUL and ISTANBUL, and `sık` does not find sik.
- Microsoft's Chinese input method keeps Ctrl+Shift+F for itself. `key-find` can be another.
- It is found over the ends of rows, where a line goes on in the next.
- What you have selected is in the box already, until you type something else. Ctrl+V pastes into
  the box.
- Esc or a click into the text closes the box. The one found last stays selected: Ctrl+Shift+C
  copies it, and typing takes you back to the newest line.

### How keys are written

Keys are `ctrl`, `alt` and `shift`, in any order, and one more, with `+` between them. That is a
letter, a digit, a sign, `f1` to `f24`, or one of `left`, `right`, `up`, `down`, `home`, `end`,
`pageup`, `pagedown`, `insert`, `delete`, `tab`, `enter`, `space`, `backspace`, `esc`, `plus`,
`minus`, `comma` and `period`. Several with commas between them all do it; `none`: nothing does.

    key-new-tab = ctrl+t
    key-copy = ctrl+shift+c, ctrl+insert
    key-split = none

- What you choose goes before what else had those keys. If you give two actions the same ones,
  the upper one in the table has them.
- A key that types has to have `ctrl` or `alt` with it. `ctrl+alt` is only for the Alt on the left,
  as Ctrl and the right one is AltGr.
- A program never sees iytty's keys, with two exceptions: those that go to other tabs while there
  is one tab, and those that go to or size panes while there is one pane.
- Alt+F4 and Alt+Space are Windows' own.
