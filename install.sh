#!/usr/bin/env bash
# Install dbx on a Mac.
#
#   From a clone:   ./install.sh
#   Without one:    gh api repos/raaidrt/dbx/contents/install.sh -H 'Accept: application/vnd.github.raw' | bash
#                   (clones the repo with gh, since it's private)
#   Update:         run it again (pulls the clone it manages)
#   Uninstall:      ./install.sh --uninstall
#
# What it does: links <bin dir>/dbx to the dbx script in a clone of the repo,
# checks the tools dbx needs, and offers to brew-install the missing ones.
# Nothing else on your system is changed.
#
# Settings (environment):
#   DBX_BIN_DIR  where the dbx command goes (default ~/.local/bin)
#   DBX_DIR      where to clone the repo when not run from one (default ~/.local/share/dbx)
#   DBX_REPO     repo to clone (default raaidrt/dbx)
set -euo pipefail

BIN_DIR="${DBX_BIN_DIR:-$HOME/.local/bin}"
CLONE_DIR="${DBX_DIR:-$HOME/.local/share/dbx}"
REPO="${DBX_REPO:-raaidrt/dbx}"
LINK="$BIN_DIR/dbx"

if [[ -t 1 ]]; then B=$'\033[1m' G=$'\033[32m' R=$'\033[31m' Y=$'\033[33m' N=$'\033[0m'; else B="" G="" R="" Y="" N=""; fi
say()  { printf '%s\n' "$*"; }
die()  { printf '%sinstall: %s%s\n' "$R" "$*" "$N" >&2; exit 1; }
# Read answers from the terminal even when this script arrives on stdin (| bash).
ask_y() { local a; [[ -r /dev/tty ]] || return 1; read -r -p "$1 Type y to confirm: " a </dev/tty; [[ "$a" == y || "$a" == Y ]]; }

[[ "$(uname -s)" == Darwin ]] || die "dbx is for macOS only (this is $(uname -s))"

# ---- uninstall ---------------------------------------------------------------
if [[ "${1:-}" == --uninstall ]]; then
  if [[ -L "$LINK" ]]; then rm "$LINK" && say "removed $LINK"
  elif [[ -e "$LINK" ]]; then die "$LINK isn't a symlink made by this script; leaving it"
  else say "dbx isn't installed in $BIN_DIR"; fi
  say "Left in place: your clone, ~/.config/dbx, the Keychain item 'dbx' and the dbx block in ~/.ssh/config."
  say "Remove the Keychain item with: security delete-generic-password -s dbx -a tailscale-api-key"
  exit 0
fi
[[ $# -eq 0 ]] || die "usage: install.sh [--uninstall]"

# ---- find or fetch the repo ---------------------------------------------------
src=""
here="${BASH_SOURCE[0]:-}"
if [[ -n "$here" && -f "$here" ]]; then
  here_dir="$(cd "$(dirname "$here")" && pwd -P)"
  [[ -f "$here_dir/dbx" ]] && src="$here_dir"
fi

if [[ -n "$src" ]]; then
  say "${B}using the clone at $src${N}"
elif [[ -d "$CLONE_DIR/.git" ]]; then
  say "${B}updating $CLONE_DIR${N}"
  git -C "$CLONE_DIR" pull --ff-only --quiet || die "couldn't update $CLONE_DIR (local changes?)"
  src="$CLONE_DIR"
else
  say "${B}cloning $REPO into $CLONE_DIR${N}"
  command -v gh >/dev/null 2>&1 || die "the repo is private: install the GitHub CLI (brew install gh), run gh auth login, then retry"
  mkdir -p "$(dirname "$CLONE_DIR")"
  gh repo clone "$REPO" "$CLONE_DIR" -- --quiet || die "gh repo clone failed (gh auth status?)"
  src="$CLONE_DIR"
fi
[[ -f "$src/dbx" ]] || die "no dbx script in $src"
chmod +x "$src/dbx"

# ---- link it ------------------------------------------------------------------
mkdir -p "$BIN_DIR"
if [[ -e "$LINK" && ! -L "$LINK" ]]; then
  die "$LINK exists and isn't a symlink; move it away and rerun"
fi
ln -sfn "$src/dbx" "$LINK"
say "${G}linked${N} $LINK -> $src/dbx"

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) say "${Y}$BIN_DIR is not on your PATH.${N} Add this line to ~/.zshrc, then open a new terminal:"
     say "    export PATH=\"$BIN_DIR:\$PATH\"" ;;
esac

# ---- tools dbx needs ----------------------------------------------------------
say "${B}checking tools${N}"
missing_brew=()
for t in jq railway; do
  if command -v "$t" >/dev/null 2>&1; then say "  ok  $t"; else say "  ${R}missing${N}  $t"; missing_brew+=("$t"); fi
done
if command -v tailscale >/dev/null 2>&1; then say "  ok  tailscale"
else say "  ${R}missing${N}  tailscale: install the Tailscale app (https://tailscale.com/download/mac) and log in"; fi
if [[ -d /Applications/Rex.app ]]; then say "  ok  Rex"
else say "  ${R}missing${N}  Rex: install the Rex app (https://superlogical.com/rex) and open it once"; fi

if ((${#missing_brew[@]})); then
  if command -v brew >/dev/null 2>&1; then
    if ask_y "Install ${missing_brew[*]} with Homebrew (brew install ${missing_brew[*]})?"; then
      brew install "${missing_brew[@]}"
    else
      say "skipped; install them yourself: brew install ${missing_brew[*]}"
    fi
  else
    say "Install Homebrew (https://brew.sh), then: brew install ${missing_brew[*]}"
  fi
fi

say
say "${G}dbx is installed.${N} Next: ${B}dbx setup${N}"
