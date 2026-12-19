# dotfiles

One repository for two kinds of machine:

- **laptop**: a thin client (macOS or Linux). It runs a terminal and SSH and holds no project code.
- **server**: where the work runs. Agents, editor and Python tooling live here.

The same files serve macOS and Linux. Differences between the two are handled inside the configuration, so the commands and keys are the same everywhere.

## Install

```sh
git clone git@github.com:lsuazo/dotfiles.git ~/Code/dotfiles
cd ~/Code/dotfiles
./install.sh laptop --dry-run   # show what would change
./install.sh laptop             # or: ./install.sh server
```

`install.sh` symlinks files into place, so the repository is the live configuration: edit a file here and the change is active. Anything already at a destination is moved to `~/.dotfiles-backup/<timestamp>/`. Running it again is safe.

Run the installer's tests with `tests/test_install.sh`.

## What goes where

| Directory | Linked to | Role |
| --- | --- | --- |
| `shell/` | `~/.bashrc`, `~/.bash_profile`, `~/.zshrc`, `~/.inputrc` | both |
| `nvim/` | `~/.config/nvim` | both |
| `git/` | `~/.config/git/config` | both |
| `tmux/` | `~/.config/tmux/tmux.conf` | both (fallback multiplexer) |
| `ghostty/` | `~/.config/ghostty/config` | laptop |
| `ssh/` | `~/.ssh/config.d/dotfiles.conf` | laptop |
| `herdr/` | `~/.config/herdr/config.toml` | server |
| `legacy/` | nothing | the previous setup, kept for reference |

Settings that belong to one machine, or must not be in a repository, go in `~/.config/shell/local.sh` (shell) and `~/.gitconfig` (git name and email). Neither is tracked.

## Programs to install

The installer links configuration only. Install the programs yourself.

**Both roles:** Neovim 0.11 or newer, git, ripgrep, the `tree-sitter` CLI and a C compiler (for syntax highlighting), and `uv` for Python.

- macOS: `brew install neovim git ripgrep tree-sitter-cli uv`
- Linux: distro packages of Neovim are often too old. Use the release tarball from the Neovim GitHub page if `nvim --version` is below 0.11.

**Laptop:** Ghostty 1.2 or newer (`brew install --cask ghostty` on macOS).

**Server:** these are not automated, so that nothing is piped into a shell without you reading it first.

1. herdr: see <https://herdr.dev/tui/docs/install/>.
2. omp: see <https://omp.sh>.
3. Connect them, so herdr shows each omp session's state: `herdr integration install omp`.
4. tmux, as the fallback.

## Shell

bash and zsh load the same `shell/common.sh`, so aliases, PATH and the prompt match whichever shell a machine uses.

- Prompt: `(venv) user@host:dir (branch)$`. The host name is green on the machine in front of you and yellow in an SSH session.
- `clip` copies standard input to the clipboard of the machine you are sitting at, locally or over SSH: `git rev-parse HEAD | clip`.
- `pbcopy` and `open` also exist on Linux.
- Git: `gs` status, `gd` diff, `gds` staged diff, `gl` log, `gsw` switch, `gwt` worktree.
- Vi keys on the command line.

## Neovim keys

Leader is Space. One letter per area; press Space and wait to see the menu.

| Keys | Action |
| --- | --- |
| **Explorer** | |
| `Space e` or `F2` | Toggle the file tree |
| `Space E` | Show the current file in the tree |
| **Find** (`Space f`) | |
| `Space ff` | Files |
| `Space fg` | Text in the project |
| `Space fw` | Word under the cursor |
| `Space fb` | Open buffers |
| `Space fr` | Recent files |
| `Space fh` / `Space fk` | Help / keymaps |
| `Space fy` / `Space fY` | Copy the file's absolute / relative path |
| **Git** (`Space g`) | |
| `Space gs` | Changed files |
| `Space gd` | Review uncommitted changes |
| `Space gm` | Review this branch against `main` |
| `Space gh` | History of this file |
| `Space gq` | Close the review |
| `]h` / `[h` | Next / previous change |
| `Space gp` / `ga` / `gr` | Preview / stage / discard the change under the cursor |
| `Space gb` | Blame the line |
| **Code** (`Space c`) | |
| `gd` / `gr` / `gi` / `K` | Definition / references / implementation / docs |
| `Space ca` | Code action |
| `Space cr` | Rename symbol |
| `Space cs` | Symbols in this file |
| `Space cf` | Format |
| `Space cd` | Show the diagnostic; `]d` / `[d` move between them |
| **Tests** (`Space t`) | |
| `Space tt` / `tf` / `tl` | Run nearest / file / last |
| `Space ts` / `to` | Summary / output |
| **Buffers** (`Space b`) | |
| `Space bn` / `bp` / `bd` | Next / previous / close |
| `Space br` | Reload files changed on disk |
| **Marks** (`Space m`) | |
| `Space ma` / `mm` | Pin this file / show pinned files |
| `Space 1` to `Space 4` | Jump to a pinned file |
| **Other** | |
| `Space w` / `Space q` | Save all / close window |
| `Space y` / `Space p` | Yank to / paste from the system clipboard |
| `Space uf` | Toggle format on save |
| `Ctrl h/j/k/l` | Move between windows |
| `jk` | Leave insert mode |

Python files are formatted on save with isort and black. Plugin versions are pinned in `nvim/lazy-lock.json`: update with `:Lazy update`, read the diff, then commit the lock file.

## Multiplexer keys

herdr and tmux share a prefix, `Ctrl z`, and both move between panes with prefix then `h/j/k/l`.

## Not verified yet

These were written without the program to hand. Check them the first time you use each one.

- `ghostty/config`: option names come from Ghostty's reference. If Ghostty reports a config error on start, `ghostty +list-themes` shows the valid theme names.
- `herdr/config.toml`: the path and setting names come from herdr's documentation. Compare with `herdr --default-config`.
- `shell/zshrc`: not run under zsh.
- Copying from Neovim on a server to the laptop's clipboard depends on herdr passing OSC 52 through to the terminal.
