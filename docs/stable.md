# What stays the same in 1.x

From 1.0 on, until there is a 2.0, what works for you goes on working after an update. This page
says what that is.

## The settings file

- **Every name in [the settings](settings.md)** stays, and so do the values it takes and what they
  mean. New settings and new values may come.
- **The keys without the file** stay, all those in [the table](settings.md#keys). An action that
  is new may take keys that went to programs before: `none` gives them back.
- What else a setting is without the file, such as a colour or a size, may change where it looks
  better. Write it into your file to keep it.
- **The names of the themes** stay. A colour of one may be corrected.
- A line that iytty cannot use never keeps it from starting.

If a name has to go after all, the old one still works for the rest of 1.x, and the bottom of the
window says what the new one is.

## Files

| | |
|---|---|
| `%APPDATA%\iytty\settings.txt` | The settings. iytty makes it when you first open it or change something on the settings screen. After that it writes only what you change there, and leaves your comments, the order and lines it does not know as they are. |
| `%APPDATA%\iytty\themes\`*name*`.txt` | Your own themes. |
| `%APPDATA%\iytty\crash.txt` | What went wrong when iytty itself did, the last time. What it says and how may change. |
| `%APPDATA%\iytty\update.txt` | What came of the last look for a new version. |
| `iytty.exe.`*version*`.old` | Beside `iytty.exe` after an update, the one before. The next look for a new version deletes it. `iytty.exe.new` is there while one comes. |

iytty keeps nothing anywhere else, nor in the registry.

## The command line

- `iytty` opens your shell, `iytty` and a command runs that.
- `iytty --wsl` opens Linux on Windows (WSL): the distribution in `wsl-distro`, or Windows' default
  one. `iytty --wsl Debian` or `iytty --wsl=Debian` opens that one. After `--wsl` or `--wsl Debian`
  there may be more for `wsl.exe`: its options, as in `iytty --wsl --cd /tmp`, or after a name a
  command, as in `iytty --wsl Debian htop`.
- `iytty --version` writes `iytty` and the version, as `iytty 1.2.3`.
- `iytty --help` writes a few lines about these; what they say may change.
- `iytty --update` gets the newest version, if this one is older, and says what it did.
- An option that is new begins with `--`.

## What does not

- How things look, and the words of messages.
- How programs are answered where Windows' own console does it otherwise: that is a mistake, and
  is corrected.
- The Windows it needs, if Microsoft no longer supports one.

## How the names are made

New ones follow the same rules.

- The first word says what it is of: `window-`, `title-`, `tab-`, `pane-`, `heart-`, `cursor-`,
  `selection-`, `font-`, `background-`, `scroll-`, `find-`, `key-`, `confirm-`, `wsl-`. What is of
  all has a name of one or two words: `theme`, `shell`, `history`.
- A colour ends with `-color`, `-background` or `-foreground`; `color0` to `color15`,
  `background` and `foreground` are the others.
- What is there or not is `on` or `off`. `none` is no colour, or no keys. Several values have
  commas between them.
- A size is in points for a font, else in pixels of a display at 100%, or in characters where
  that is said.
