#!/bin/sh
#
# Set up (or repair) this machine from the dotfiles repo. Safe to re-run.
#
#   sh -c "$(curl -fsSL https://raw.githubusercontent.com/harshadnawathe/.files/master/bootstrap.sh)"
#
# Run as `sh -c "$(curl ...)"`, not `curl ... | sh`: the Homebrew installer
# and sudo need stdin to be the terminal.

set -eu

REPO_URL=https://github.com/harshadnawathe/.files.git
DOTFILES=$HOME/.files

step() { printf '\n\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarning:\033[0m %s\n' "$*" >&2; }
die()  { printf '\033[1;31merror:\033[0m %s\n' "$*" >&2; exit 1; }

[ "$(uname -s)" = Darwin ] || die "macOS only"

#
# 1. Xcode Command Line Tools (git, make, clang)
#
step "Xcode Command Line Tools"
if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install
  die "finish the Command Line Tools installer, then run this script again"
fi

#
# 2. Homebrew
#
step "Homebrew"
if [ -x /opt/homebrew/bin/brew ]; then
  BREW=/opt/homebrew/bin/brew
elif [ -x /usr/local/bin/brew ]; then
  BREW=/usr/local/bin/brew
else
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  BREW=/opt/homebrew/bin/brew
  [ -x $BREW ] || BREW=/usr/local/bin/brew
fi
eval "$($BREW shellenv)"

#
# 3. The repo
#
step "Dotfiles repo at $DOTFILES"
if [ -d "$DOTFILES/.git" ]; then
  git -C "$DOTFILES" pull --ff-only || warn "could not fast-forward $DOTFILES; continuing with the local copy"
elif [ -e "$DOTFILES" ]; then
  die "$DOTFILES exists but is not a git repo"
else
  git clone "$REPO_URL" "$DOTFILES"
fi

#
# 4. Real directories for stow to link into
#
# stow folds a package into one symlink when the target directory does not
# exist yet. For ~/.config that meant ~/.config -> ~/.files/.config, so every
# app's state (tokens included) landed in the repo. With real directories in
# place stow links each app's directory instead, and anything not in the repo
# stays out of it.
step "Directories"

if [ -L "$HOME/.config" ]; then
  case $(readlink "$HOME/.config") in
    .files/.config|"$DOTFILES/.config")
      rm "$HOME/.config"
      mkdir "$HOME/.config"
      # Move out what apps wrote into the repo through the old link: any
      # top-level entry git knows nothing about.
      for entry in "$DOTFILES"/.config/* "$DOTFILES"/.config/.[!.]*; do
        [ -e "$entry" ] || continue
        rel=.config/${entry##*/}
        if [ -z "$(git -C "$DOTFILES" ls-files -- "$rel" | head -n 1)" ] \
           && ! git -C "$DOTFILES" check-ignore -q -- "$rel"; then
          echo "moving untracked $rel out of the repo"
          mv "$entry" "$HOME/.config/"
        fi
      done
      ;;
    *) die "~/.config is a symlink to $(readlink "$HOME/.config"); fix it by hand" ;;
  esac
fi

mkdir -p \
  "$HOME/.config" \
  "$HOME/.local/bin" \
  "$HOME/.local/share" \
  "$HOME/.local/state" \
  "$HOME/.cache/zsh" \
  "$HOME/Library/Application Support" \
  "$HOME/code"

#
# 5. stow
#
step "Linking dotfiles"
brew list stow >/dev/null 2>&1 || brew install stow

# Plain files in the way (a fresh ~/.zprofile, say) are moved aside rather
# than overwritten. stow -n reports them without changing anything.
stamp=$(date +%Y%m%d%H%M%S)
stow -n -d "$DOTFILES" -t "$HOME" --restow . 2>&1 \
  | sed -n -e 's/.*over existing target \(.*\) since.*/\1/p' \
           -e 's/.*existing target is not owned by stow: \(.*\)/\1/p' \
           -e 's/.*existing target is neither a link nor a directory: \(.*\)/\1/p' \
  | while IFS= read -r target; do
      echo "backing up ~/$target -> ~/$target.bak-$stamp"
      mv "$HOME/$target" "$HOME/$target.bak-$stamp"
    done

stow -d "$DOTFILES" -t "$HOME" --restow .

#
# 6. Packages
#
step "Packages (brew file install)"
export HOMEBREW_BREWFILE_ON_REQUEST=1
HOSTNAME=${HOSTNAME:-$(hostname)}
export HOSTNAME

# Homebrew refuses formulae from untrusted taps. The trust list lives under
# XDG_CONFIG_HOME, which .zshenv sets but this sh script never reads.
export XDG_CONFIG_HOME="$HOME/.config"
third_party_taps=$(
  awk '$1 == "tap" && $2 !~ /^homebrew\// { print $2 }' \
    "$DOTFILES"/.config/brewfile/Brewfile* | sort -u
)
if [ -n "$third_party_taps" ]; then
  # shellcheck disable=SC2086 # one tap per word
  brew trust --tap $third_party_taps
fi

brew list brew-file >/dev/null 2>&1 || brew install rcmdnk/file/brew-file
brew file install

#
# 7. Rectangle
#
# Rectangle cannot be stowed (see README). Seed it only once: it renames the
# file after applying it, so an existing RectangleConfig*.json means done.
step "Rectangle"
rect="$HOME/Library/Application Support/Rectangle"
if ls "$rect"/RectangleConfig*.json >/dev/null 2>&1; then
  echo "already seeded"
else
  mkdir -p "$rect"
  cp "$DOTFILES/assets/rectangle/RectangleConfig.json" "$rect/"
  echo "seeded; launch Rectangle and accept the import prompt"
fi

#
# 8. Zed font
#
# Zed's settings are stowed, but the font they name has to be built from the
# Monaspace cask. Not fatal: Zed falls back to another font without it.
step "Zed font"
if [ -d /Applications/Zed.app ]; then
  "$DOTFILES/bin/zed-monaspace" --font-only \
    || warn "could not set up Zed's font; run zed-monaspace --font-only later"
else
  echo "Zed is not installed; skipping"
fi

step "Done"
cat <<'EOF'
Next:
  1. Open Ghostty. The first zsh start installs zinit and its plugins
     (fzf, starship, zoxide, mise, atuin, tv, carapace, ...).
  2. In that shell: mise install
  3. Open nvim once to let lazy.nvim install plugins.
EOF
