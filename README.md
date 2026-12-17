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

On macOS with Homebrew: `brew install zig@0.15 zstd` (macOS already ships
ncurses). `zig@0.15` is
keg-only, so either put `$(brew --prefix zig@0.15)/bin` on your `PATH` or pass
`ZIG=$(brew --prefix zig@0.15)/bin/zig` to `make`.

## Install

```
git clone https://github.com/SenihOk/ncdu-ShiftSelect.git
cd ncdu-ShiftSelect
make
sudo make install PREFIX=/usr/local
```

This installs the binary as `ncdu`, replacing any other ncdu in the same
location. You can also just run `zig build` and use `zig-out/bin/ncdu`
directly.

## Credits and license

ncdu is written by Yorhel and released under the MIT license; see
[LICENSES/MIT.txt](LICENSES/MIT.txt). The official repository is
<https://code.blicky.net/yorhel/ncdu>. Please report bugs in the shift-select
feature to this fork, not to upstream ncdu.
