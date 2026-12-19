#!/usr/bin/env bash
# Link this repository's configuration into place.
#
# Usage: ./install.sh <laptop|server> [--dry-run]
#
#   laptop  thin client: shell, nvim, git, tmux, Ghostty, SSH options
#   server  where the work runs: shell, nvim, git, tmux, herdr
#
# Files are symlinked, so the repository is always the live configuration.
# Anything already at a destination is moved to ~/.dotfiles-backup/<timestamp>/
# before the link is made. Re-running is safe and changes nothing that is
# already correct.
#
# Written for bash 3.2, which is what macOS ships.
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
ROLE=""
DRY_RUN=0

usage() {
  sed -n '2,13p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

say() {
  printf '%s\n' "$*"
}

fail() {
  printf 'install.sh: %s\n' "$*" >&2
  exit 1
}

# Run a command, or print it when --dry-run was given.
run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    say "  would run: $*"
  else
    "$@"
  fi
}

# link <path inside the repo> <destination>
link() {
  local source="$REPO_DIR/$1"
  local destination="$2"

  [ -e "$source" ] || fail "missing from the repository: $1"

  if [ -L "$destination" ] && [ "$(readlink "$destination")" = "$source" ]; then
    say "ok       $destination"
    return
  fi

  if [ -e "$destination" ] || [ -L "$destination" ]; then
    local backup="$BACKUP_DIR/${destination#"$HOME"/}"
    say "backup   $destination -> $backup"
    run mkdir -p "$(dirname "$backup")"
    run mv "$destination" "$backup"
  fi

  say "link     $destination -> $source"
  run mkdir -p "$(dirname "$destination")"
  run ln -s "$source" "$destination"
}

link_common() {
  link shell/bashrc "$HOME/.bashrc"
  link shell/bash_profile "$HOME/.bash_profile"
  link shell/zshrc "$HOME/.zshrc"
  link shell/inputrc "$HOME/.inputrc"
  link nvim "$CONFIG_HOME/nvim"
  link git/config "$CONFIG_HOME/git/config"
  link tmux/tmux.conf "$CONFIG_HOME/tmux/tmux.conf"

  # `git config --global` writes to ~/.gitconfig only if it exists. Without
  # it, your name and email would be written into this repository.
  if [ ! -e "$HOME/.gitconfig" ]; then
    say "create   $HOME/.gitconfig (for your name, email and local settings)"
    run touch "$HOME/.gitconfig"
  fi
}

link_laptop() {
  link ghostty/config "$CONFIG_HOME/ghostty/config"

  # SSH options go in an included file, so ~/.ssh/config stays yours.
  run mkdir -p "$HOME/.ssh/config.d"
  run chmod 700 "$HOME/.ssh" "$HOME/.ssh/config.d"
  link ssh/config "$HOME/.ssh/config.d/dotfiles.conf"

  if ! grep -qs '^Include config.d/\*' "$HOME/.ssh/config"; then
    say ""
    say "One manual step: put this line at the very top of ~/.ssh/config"
    say "so the SSH options take effect:"
    say ""
    say "    Include config.d/*"
  fi
}

link_server() {
  link herdr/config.toml "$CONFIG_HOME/herdr/config.toml"
}

for argument in "$@"; do
  case "$argument" in
    laptop | server) ROLE="$argument" ;;
    --dry-run) DRY_RUN=1 ;;
    -h | --help)
      usage
      exit 0
      ;;
    *) fail "unknown argument: $argument (try --help)" ;;
  esac
done

[ -n "$ROLE" ] || {
  usage >&2
  exit 2
}

say "Installing dotfiles for role: $ROLE"
link_common
case "$ROLE" in
  laptop) link_laptop ;;
  server) link_server ;;
esac
say ""
say "Done. Open a new shell to pick up the changes."
