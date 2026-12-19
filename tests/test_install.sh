#!/usr/bin/env bash
# Behavior tests for install.sh. Each test runs the installer against a
# throwaway home directory and checks what a user would observe.
#
# Usage: tests/test_install.sh
set -uo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FAILURES=0
TEST_HOME=""

setup() {
  TEST_HOME="$(mktemp -d)"
}

teardown() {
  rm -rf "$TEST_HOME"
}

run_installer() {
  HOME="$TEST_HOME" XDG_CONFIG_HOME="$TEST_HOME/.config" "$REPO_DIR/install.sh" "$@"
}

check() {
  local description="$1"
  shift
  if "$@"; then
    printf 'ok    %s\n' "$description"
  else
    printf 'FAIL  %s\n' "$description"
    FAILURES=$((FAILURES + 1))
  fi
}

links_into_repo() {
  [ -L "$1" ] && [ "$(readlink "$1")" = "$REPO_DIR/$2" ]
}

is_absent() {
  [ ! -e "$1" ] && [ ! -L "$1" ]
}

test_laptop_gets_client_configuration() {
  setup
  run_installer laptop >/dev/null
  check "laptop: shell is linked" links_into_repo "$TEST_HOME/.bashrc" shell/bashrc
  check "laptop: nvim is linked" links_into_repo "$TEST_HOME/.config/nvim" nvim
  check "laptop: Ghostty is linked" links_into_repo "$TEST_HOME/.config/ghostty/config" ghostty/config
  check "laptop: SSH options are linked" links_into_repo "$TEST_HOME/.ssh/config.d/dotfiles.conf" ssh/config
  check "laptop: no server tooling" is_absent "$TEST_HOME/.config/herdr"
  teardown
}

test_server_gets_no_client_configuration() {
  setup
  run_installer server >/dev/null
  check "server: nvim is linked" links_into_repo "$TEST_HOME/.config/nvim" nvim
  check "server: herdr is linked" links_into_repo "$TEST_HOME/.config/herdr/config.toml" herdr/config.toml
  check "server: no Ghostty" is_absent "$TEST_HOME/.config/ghostty"
  check "server: no SSH client options" is_absent "$TEST_HOME/.ssh"
  teardown
}

test_existing_files_are_backed_up_not_lost() {
  setup
  printf 'my old settings\n' >"$TEST_HOME/.bashrc"
  run_installer server >/dev/null
  check "existing file: replaced by a link" links_into_repo "$TEST_HOME/.bashrc" shell/bashrc
  check "existing file: content kept in a backup" \
    grep -rqs 'my old settings' "$TEST_HOME/.dotfiles-backup"
  teardown
}

test_running_twice_changes_nothing() {
  setup
  run_installer server >/dev/null
  run_installer server >/dev/null
  check "second run: still linked" links_into_repo "$TEST_HOME/.bashrc" shell/bashrc
  check "second run: nothing backed up" is_absent "$TEST_HOME/.dotfiles-backup"
  teardown
}

test_dry_run_touches_nothing() {
  setup
  run_installer laptop --dry-run >/dev/null
  check "dry run: no shell link" is_absent "$TEST_HOME/.bashrc"
  check "dry run: no config directory" is_absent "$TEST_HOME/.config"
  check "dry run: no SSH directory" is_absent "$TEST_HOME/.ssh"
  teardown
}

test_missing_role_is_an_error() {
  setup
  run_installer >/dev/null 2>&1
  check "no role: exits with an error" [ $? -ne 0 ]
  check "no role: installs nothing" is_absent "$TEST_HOME/.bashrc"
  teardown
}

test_unknown_argument_is_an_error() {
  setup
  run_installer desktop >/dev/null 2>&1
  check "unknown role: exits with an error" [ $? -ne 0 ]
  check "unknown role: installs nothing" is_absent "$TEST_HOME/.bashrc"
  teardown
}

test_laptop_gets_client_configuration
test_server_gets_no_client_configuration
test_existing_files_are_backed_up_not_lost
test_running_twice_changes_nothing
test_dry_run_touches_nothing
test_missing_role_is_an_error
test_unknown_argument_is_an_error

if [ "$FAILURES" -gt 0 ]; then
  printf '\n%d check(s) failed\n' "$FAILURES"
  exit 1
fi
printf '\nAll checks passed\n'
