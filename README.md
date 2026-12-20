# dotfiles

One repository for two kinds of machine:

- **laptop**: a thin client (macOS or Linux). It runs a terminal and SSH and holds no project code.
- **server**: where the work runs. Agents, editor and Python tooling live here.

The same files serve macOS and Linux. Differences between the two are handled inside the configuration, so the commands and keys are the same everywhere.

The stack: Ghostty (terminal) on the laptop, SSH to the server, herdr (workspaces and panes) on the server, with omp (coding agent) and Neovim running in herdr's panes. tmux is installed as a fallback for herdr.

Contents:

1. [Set up a laptop](#set-up-a-laptop)
2. [Set up a server or VM](#set-up-a-server-or-vm)
3. [Day to day](#day-to-day)
4. [Reference](#reference): what goes where, shell, Neovim keys
5. [Not verified yet](#not-verified-yet)

---

## Set up a laptop

### 1. Install the programs

macOS:

```sh
brew install neovim git ripgrep tree-sitter-cli uv
brew install --cask ghostty
```

Linux: install git, ripgrep, a C compiler and Ghostty from your distribution. Then:

- **Neovim 0.11 or newer.** Distribution packages are often older. If `nvim --version` is below 0.11, use the release tarball:
  ```sh
  curl -LO https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
  sudo tar -C /opt -xzf nvim-linux-x86_64.tar.gz
  sudo ln -sf /opt/nvim-linux-x86_64/bin/nvim /usr/local/bin/nvim
  ```
- **tree-sitter CLI** (for syntax highlighting): `npm install -g tree-sitter-cli`, or the binary from its GitHub releases.
- **uv**: see <https://docs.astral.sh/uv/getting-started/installation/>.

### 2. Clone the repository

```sh
git clone git@github.com:lsuazo/dotfiles.git ~/Important/dotfiles
cd ~/Important/dotfiles
```

Always run the installer from this real path, not through a symlink to it. The installer records the path it is run from in every link it creates.

### 3. Clear old Neovim state (only when replacing an older config)

```sh
mv ~/.local/share/nvim ~/.local/share/nvim.old
mv ~/.local/state/nvim ~/.local/state/nvim.old
```

### 4. Run the installer

```sh
./install.sh laptop --dry-run   # show what would change
./install.sh laptop
```

It symlinks files into place, so the repository is the live configuration: edit a file here and the change is active. Anything already at a destination is moved to `~/.dotfiles-backup/<timestamp>/`. Running it again is safe.

### 5. Finish by hand

- **SSH options.** Put this as the first line of `~/.ssh/config`:
  ```
  Include config.d/*
  ```
- **Git identity.** In `~/.gitconfig`, which is not tracked:
  ```sh
  git config --global user.name "Your Name"
  git config --global user.email "you@example.com"
  ```
- **Machine-specific shell settings.** Anything from your old shell files that you still need (PATH additions, tool setup lines, API keys) goes in `~/.config/shell/local.sh`. It is loaded by the shell and not tracked. The old files are in `~/.dotfiles-backup/`.

### 6. Set up access to the servers

- **Tailscale.** Install it from <https://tailscale.com/download> and sign in. In the admin console, keep device approval and key expiry on. Protect the account you sign in with using a passkey or hardware key.
- **SSH key on a hardware key.** With a YubiKey plugged in:
  ```sh
  ssh-keygen -t ed25519-sk -O verify-required -f ~/.ssh/id_ed25519_sk
  ```
  The private key cannot leave the hardware key, and every connection needs a touch. If the command fails on macOS, the built-in SSH lacks security-key support: `brew install openssh` and open a new terminal. Repeat with the second YubiKey, into a different file, as the backup.
- **A host entry** per server in `~/.ssh/config`, below the Include line:
  ```
  Host dev1
      HostName dev1.your-tailnet.ts.net
      User your-user
      IdentityFile ~/.ssh/id_ed25519_sk
  ```

### 7. Check it

Open a new Ghostty window.

- Ghostty starts without a config error.
- The prompt reads `user@host:dir (branch)$`.
- `ls` shows directories in purple, and `gs` prints git status.
- `echo hi | clip` puts "hi" on the clipboard.
- `nvim` installs its plugins on first start. Then `:Lazy` and `:Mason` show no errors, `Space e` opens the file tree, and saving a Python file formats it.
- `ssh dev1` asks for a touch on the hardware key.

### Optional: herdr on the laptop

The laptop role does not link herdr's configuration. To use herdr locally:

```sh
brew install herdr
mkdir -p ~/.config/herdr
ln -s ~/Important/dotfiles/herdr/config.toml ~/.config/herdr/config.toml
```

---

## Set up a server or VM

Do this on each machine or VM where work runs. Log in over SSH first.

### 1. Install the programs

On Debian or Ubuntu:

```sh
sudo apt update
sudo apt install git ripgrep tmux build-essential curl
```

Then Neovim, the tree-sitter CLI and uv, as in step 1 of the laptop section.

**herdr.** Download the binary for the machine from herdr's GitHub releases (`herdr-linux-x86_64` or `herdr-linux-aarch64`), then:

```sh
chmod +x herdr-linux-x86_64
mkdir -p ~/.local/bin && mv herdr-linux-x86_64 ~/.local/bin/herdr
```

Other routes are at <https://herdr.dev/tui/docs/install/>.

**omp.** The project's installer is a script. Read it before running it:

```sh
curl -fsSL https://omp.sh/install | less
curl -fsSL https://omp.sh/install | sh
```

### 2. Clone and install

```sh
git clone https://github.com/lsuazo/dotfiles.git ~/Important/dotfiles
cd ~/Important/dotfiles
./install.sh server
```

Clone over HTTPS here, so the server needs no GitHub key just to read its configuration.

### 3. Connect herdr and omp

```sh
herdr integration install omp
```

Without this, herdr cannot show whether an omp session is working, waiting or done.

### 4. Give omp its credentials

omp's API keys never go in this repository. Put them in `~/.config/shell/local.sh` on the server as environment variables, or in omp's own credential store. Give each VM its own key with the narrowest scope it needs, not a copy of a key used elsewhere.

The same applies to git: on a server, use a deploy key or a fine-grained token limited to the repositories that VM works on.

### 5. Harden SSH on the server

In `/etc/ssh/sshd_config.d/10-hardening.conf`:

```
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
AllowAgentForwarding no
```

Add your laptop's public key (`~/.ssh/id_ed25519_sk.pub`) to `~/.ssh/authorized_keys` on the server **before** restarting sshd, and keep the current session open until a second login works.

### 6. Check it

- The prompt shows the host name in yellow, which marks an SSH session.
- `herdr` starts, and `Ctrl z` then `h/j/k/l` moves between panes.
- `omp` starts in a herdr pane, and herdr shows its state.
- In Neovim, `Space y` on a selection copies it to the laptop's clipboard.
- `uv --version` works.

---

## Day to day

- **Change a setting:** edit the file in this repository. It is already live. Commit and push, then `git pull` on the other machines.
- **A new file to link:** add it to `install.sh`, add a check to `tests/test_install.sh`, and run `tests/test_install.sh`.
- **Update Neovim plugins:** `:Lazy update`, read the diff of `nvim/lazy-lock.json`, then commit it. Every machine then installs the same reviewed versions.
- **Start a Python project:** `uv init`, or in an existing one `uv sync`. In a new git worktree, run `uv sync` again to give it its own environment.
- **Undo the installer for one file:** remove the link and move the backup into place:
  ```sh
  rm ~/.zshrc && mv ~/.dotfiles-backup/<timestamp>/.zshrc ~/.zshrc
  ```

---

## Reference

### What goes where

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

Not tracked, by design: `~/.config/shell/local.sh` (machine-specific shell settings and secrets) and `~/.gitconfig` (git name and email).

There is no omp configuration in the repository yet.

### Shell

bash and zsh load the same `shell/common.sh`, so aliases, PATH and the prompt match whichever shell a machine uses.

- Prompt: `(venv) user@host:dir (branch)$`. The host name is green on the machine in front of you and yellow in an SSH session.
- `clip` copies standard input to the clipboard of the machine you are sitting at, locally or over SSH: `git rev-parse HEAD | clip`.
- `pbcopy` and `open` also exist on Linux.
- Git: `gs` status, `gd` diff, `gds` staged diff, `gl` log, `gsw` switch, `gwt` worktree.
- Vi keys on the command line.
- Directories are listed in purple.

### Multiplexer keys

herdr and tmux share a prefix, `Ctrl z`, and both move between panes with prefix then `h/j/k/l`.

### Neovim keys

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

Python files are formatted on save with isort and black.

---

## Not verified yet

These were written without the program or machine to hand. Check each the first time you use it, and delete the line once it holds.

- **Server setup, steps 1 to 6:** no server exists yet, so none of it has been run.
- **Hardware-key steps:** written before the keys arrived.
- `ghostty/config`: option names come from Ghostty's reference. If Ghostty reports a config error on start, `ghostty +list-themes` shows the valid theme names.
- `herdr/config.toml`: the path and setting names come from herdr's documentation. Compare with `herdr --default-config`. herdr's telemetry opt-out has not been found yet; add it here once it is.
- `shell/zshrc`: not run under zsh by its author.
- The macOS directory color (`LSCOLORS`) was not run on macOS.
- Copying from Neovim on a server to the laptop's clipboard depends on herdr passing OSC 52 through to the terminal.
