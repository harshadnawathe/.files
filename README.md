# .files (Dot files)

This repository contains the configuration files
for various applications I use on my MacBook.

> [!NOTE]
> Clone this repository to `~/.files` in your home directory.

## Installation

On a new machine (or to repair an existing one; it is safe to re-run):

```sh
sh -c "$(curl -fsSL https://raw.githubusercontent.com/harshadnawathe/.files/master/bootstrap.sh)"
```

`bootstrap.sh` installs the Xcode Command Line Tools and Homebrew, clones this
repo to `~/.files` (or fast-forwards it), creates real `~/.config`,
`~/.local` and `~/.cache` directories, runs `stow`, runs `brew file install`,
seeds Rectangle and, if Zed is installed, builds its font with
`zed-monaspace`. Then open Ghostty (the first zsh start installs zinit and its
plugins) and run `mise install`.

Real directories matter: if `~/.config` does not exist, stow links the whole
directory to the repo and every app's state, tokens included, ends up inside
it. The script converts such a link and moves the untracked entries out.

Rectangle cannot be stowed: it treats `~/Library/Application Support/Rectangle/`
as a one-shot inbox and refuses a config that is a symlink. The script copies
`assets/rectangle/RectangleConfig.json` in once; Rectangle applies it and
renames it. To capture new settings, export from Rectangle and overwrite that
file.

## Managing Packages

Packages live in `.config/brewfile/`:

- `Brewfile` — shared by every machine; its `main` line hands writes to the
  machine file below.
- `Brewfile.<hostname>` — this machine only: things exclusive to it, plus
  anything still on trial.

`brew-wrap` rewrites `Brewfile.<hostname>` after every `brew` command, so new
installs land there automatically. Only packages installed on request are
recorded (`HOMEBREW_BREWFILE_ON_REQUEST`); dependencies are left to Homebrew.

Once a trial package has earned its place on every machine, promote it:

```sh
brewfile-promote atuin carapace claude
```

> [!IMPORTANT]
> Run `brew file install` immediately after `git pull`, before any other `brew`
> command. `brew file init` prunes every Brewfile down to what is installed
> here, so running it on a machine that is behind will delete the packages it
> is missing from the shared `Brewfile`.
