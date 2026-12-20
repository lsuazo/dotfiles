# Shared by bash and zsh, on macOS and Linux. Sourced from bashrc and zshrc.
# Keep this file to syntax both shells accept.
#
# The aim is that the same commands behave the same way on every machine:
# the differences between the two systems are absorbed here.

case "$(uname -s)" in
  Darwin) DOT_OS="mac" ;;
  Linux) DOT_OS="linux" ;;
  *) DOT_OS="other" ;;
esac
export DOT_OS

# --- PATH -------------------------------------------------------------------

if [ "$DOT_OS" = "mac" ] && [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) PATH="$HOME/.local/bin:$PATH" ;;
esac
export PATH

# --- Editor -----------------------------------------------------------------

if command -v nvim >/dev/null 2>&1; then
  export EDITOR="nvim"
else
  export EDITOR="vim"
fi
export VISUAL="$EDITOR"
alias v='$EDITOR'

# --- Listing and searching --------------------------------------------------

# BSD ls (macOS) and GNU ls (Linux) spell "color" differently.
if ls --color=auto >/dev/null 2>&1; then
  alias ls='ls --color=auto'
else
  alias ls='ls -G'
fi

# Directories in bold purple. The default dark blue is hard to read on a dark
# background. GNU ls reads LS_COLORS and BSD ls reads LSCOLORS, so set both.
if command -v dircolors >/dev/null 2>&1; then
  eval "$(dircolors -b)"
fi
LS_COLORS="${LS_COLORS:+$LS_COLORS:}di=1;35"
LSCOLORS="Fxfxcxdxbxegedabagacad"
export LS_COLORS LSCOLORS

alias ll='ls -alF'
alias la='ls -A'
alias grep='grep --color=auto'

# --- Git --------------------------------------------------------------------

alias gs='git status --short --branch'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph -20'
alias gsw='git switch'
alias gwt='git worktree'

# --- Clipboard and "open", spelled the same everywhere ----------------------

# clip: copy standard input to the clipboard of the machine you are sitting
# at. It goes through the terminal (OSC 52), so it works locally and over SSH.
#   git rev-parse HEAD | clip
clip() {
  printf '\033]52;c;%s\a' "$(base64 | tr -d '\n')"
}

if [ "$DOT_OS" = "linux" ]; then
  if ! command -v pbcopy >/dev/null 2>&1; then
    alias pbcopy='clip'
  fi
  if ! command -v open >/dev/null 2>&1 && command -v xdg-open >/dev/null 2>&1; then
    alias open='xdg-open'
  fi
fi

# --- Python -----------------------------------------------------------------

# The prompt shows the active virtualenv itself (see bashrc and zshrc).
export VIRTUAL_ENV_DISABLE_PROMPT=1

# --- Prompt helpers ---------------------------------------------------------

# Name of the active virtualenv. A uv environment is always called ".venv",
# so use the project directory's name for those.
dot_venv_name() {
  [ -n "${VIRTUAL_ENV:-}" ] || return 0
  local name="${VIRTUAL_ENV##*/}"
  if [ "$name" = ".venv" ]; then
    name="${VIRTUAL_ENV%/*}"
    name="${name##*/}"
  fi
  printf '%s' "$name"
}

dot_git_branch() {
  git symbolic-ref --quiet --short HEAD 2>/dev/null
}

# True in a shell reached over SSH. The prompt colors the host name
# differently there, so it is obvious which machine a command will run on.
dot_is_remote() {
  [ -n "${SSH_CONNECTION:-}" ] || [ -n "${SSH_TTY:-}" ]
}

# --- Machine-specific settings ----------------------------------------------

# Anything that belongs to one machine, or must not be in a repository,
# goes in this file. It is not tracked.
if [ -f "$HOME/.config/shell/local.sh" ]; then
  # shellcheck disable=SC1091
  . "$HOME/.config/shell/local.sh"
fi
