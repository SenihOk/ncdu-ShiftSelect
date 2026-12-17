<!--
SPDX-FileCopyrightText: Yorhel <projects@yorhel.nl>
SPDX-License-Identifier: MIT
-->

# ncdu-ShiftSelect

A fork of [ncdu](https://dev.yorhel.nl/ncdu) 2.x by Yorhel that adds
**multi-select deletion**: select several files or folders with Shift+Up/Down
and delete them all with a single confirmation.

Everything else works exactly like upstream ncdu.

## What's new: Shift-select delete

Upstream ncdu deletes one item at a time and asks for confirmation each time.
Clearing out a directory full of old files means pressing `d`, confirming,
and repeating for every item. ncdu-ShiftSelect lets you do it in one go:

| Key                  | Action                                                        |
| -------------------- | ------------------------------------------------------------- |
| `Shift+Up/Down`      | Start or extend a selection from the cursor                   |
| `d`                  | Delete every selected item, after one confirmation prompt     |
| `Left` / `Right`     | Clear the selection, then navigate as usual                   |
| Any other key        | Clear the selection, then do what that key normally does      |

- Selected rows are highlighted, and the status bar shows how many items are
  selected and their combined size.
- The confirmation prompt is the familiar ncdu one ("yes", "no", "don't ask me
  again"), shown once for the whole selection. If any selected item is a
  directory, it warns that all of its contents will be deleted too.
- The selection only exists to delete things. It is cleared by any other key,
  so it never changes how the rest of ncdu behaves.
- The `/..` (parent directory) row can be part of a selection but is never
  deleted.
- If an error occurs, the usual "abort / ignore / ignore all" options apply.
  Aborting stops the deletion and leaves the remaining selected items alone.
- Works with `--delete-command` too: the command is run on each selected item.

## Description

Ncdu is a disk usage analyzer with an ncurses interface. It is designed to find
space hogs on a remote server where you don't have an entire graphical setup
available, but it is a useful tool even on regular desktop systems. Ncdu aims
to be fast, simple and easy to use, and should be able to run in any minimal
POSIX-like environment with ncurses installed.

See the [ncdu 2 release announcement](https://dev.yorhel.nl/doc/ncdu2) for
information about the differences between this Zig implementation (2.x) and the
C version (1.x).

## Requirements

- Zig 0.14 or 0.15
- Some sort of POSIX-like OS
- ncurses
- libzstd

On macOS with Homebrew: `brew install zig@0.15 zstd pkgconf` (macOS already
ships ncurses; `pkg-config` is needed to find it). `zig@0.15` is keg-only, so
either put `$(brew --prefix zig@0.15)/bin` on your `PATH` or pass
`ZIG=$(brew --prefix zig@0.15)/bin/zig` to `make`.

## Install

### Homebrew (macOS and Linux)

```
brew tap senihok/tap
brew trust senihok/tap

# Use the fork as your ncdu (installs ncdu-ss and ncdu):
brew install senihok/tap/ncdu-ss

# Or keep the official ncdu and add the fork as ncdu-ss only:
brew install senihok/tap/ncdu-shiftselect
```

`ncdu-ss` conflicts with Homebrew's own `ncdu`: if that is installed, Homebrew
stops with a message and changes nothing. See
[SenihOk/homebrew-tap](https://github.com/SenihOk/homebrew-tap) for details.

### From source

```
git clone https://github.com/SenihOk/ncdu-ShiftSelect.git
cd ncdu-ShiftSelect
make
sudo make install PREFIX=/usr/local
```

The program is installed as **`ncdu-ss`** (man page: `man ncdu-ss`), so it
never overwrites an ncdu you already have. On top of that, `make install`
adds an `ncdu` → `ncdu-ss` symlink **only if no other ncdu is found**:

- No ncdu on your system: you can run this fork as `ncdu` or `ncdu-ss`.
- ncdu already installed (Homebrew, apt, ...): it is left alone, and you run
  this fork as `ncdu-ss`.

You can override the check with `NCDU_LINK`:

| Setting             | Behaviour                                                        |
| ------------------- | ---------------------------------------------------------------- |
| `NCDU_LINK=auto`    | Default. Link only if no `ncdu` is on `PATH` or in the bin dir   |
| `NCDU_LINK=yes`     | Link even if another ncdu exists elsewhere on `PATH`             |
| `NCDU_LINK=no`      | Never create the `ncdu` link                                     |

An existing `ncdu` file in the install directory is never overwritten, even
with `NCDU_LINK=yes`. `sudo make uninstall` removes `ncdu-ss`, and removes the
`ncdu` link only if it still points to `ncdu-ss`.

The check happens once, at install time. If you install the official ncdu
later, which one `ncdu` runs depends on the order of your `PATH`; `ncdu-ss`
always runs this fork. Note that `sudo` may use a different `PATH` than your
shell, so if an ncdu you have isn't detected, use `NCDU_LINK=no`.

You can also skip installing: run `zig build` and use `zig-out/bin/ncdu`
directly.

## Credits and license

ncdu is written by Yorhel and released under the MIT license; see
[LICENSES/MIT.txt](LICENSES/MIT.txt). The official repository is
<https://code.blicky.net/yorhel/ncdu>. Please report bugs in the shift-select
feature to this fork, not to upstream ncdu.
