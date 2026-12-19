-- Entry point. Requires Neovim 0.11 or newer.
-- Layout:
--   lua/config/   options, keymaps and autocmds that need no plugins
--   lua/plugins/  one file per concern, loaded by lazy.nvim

-- Leader must be set before plugins register their mappings.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("config.options")
require("config.keymaps")
require("config.autocmds")

-- Bootstrap lazy.nvim.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    error("Failed to clone lazy.nvim:\n" .. out)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  spec = { { import = "plugins" } },
  -- Versions come from lazy-lock.json. Update on purpose with :Lazy update,
  -- review the diff, then commit the lock file.
  checker = { enabled = false },
  change_detection = { notify = false },
  install = { colorscheme = { "catppuccin", "habamax" } },
})
