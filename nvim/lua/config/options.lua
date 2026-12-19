local opt = vim.opt

-- Indentation. Filetype plugins override this where a language has a
-- convention (Python uses 4 spaces).
opt.expandtab = true
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2

-- Display.
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.termguicolors = true
opt.scrolloff = 5
opt.splitright = true
opt.splitbelow = true

-- Search.
opt.hlsearch = true
opt.incsearch = true
opt.ignorecase = true
opt.smartcase = true

-- Folding: by indent, everything open by default.
opt.foldmethod = "indent"
opt.foldenable = false
opt.foldlevel = 99
opt.foldlevelstart = 99

-- Editing.
opt.mouse = "a"
opt.undofile = true
opt.updatetime = 250
opt.timeoutlen = 400

-- Agents edit files underneath the editor. Pick up their changes when the
-- buffer has no unsaved edits (see config/autocmds.lua for the triggers).
opt.autoread = true

-- Clipboard. Locally Neovim finds the system clipboard by itself (pbcopy on
-- macOS, wl-copy or xclip on Linux). Over SSH there is no system clipboard on
-- the server, so copy through the terminal with OSC 52, which reaches the
-- laptop's clipboard. Paste with the terminal's own paste key: reading the
-- clipboard over OSC 52 prompts or hangs in many terminals, so "+p returns
-- the last yank instead.
if vim.env.SSH_TTY or vim.env.SSH_CONNECTION then
  local osc52 = require("vim.ui.clipboard.osc52")

  local function paste_last_yank()
    return { vim.split(vim.fn.getreg('"'), "\n"), vim.fn.getregtype('"') }
  end

  vim.g.clipboard = {
    name = "OSC 52 (copy only)",
    copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
    paste = { ["+"] = paste_last_yank, ["*"] = paste_last_yank },
  }
end
