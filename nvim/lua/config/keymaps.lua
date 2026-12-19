-- Mappings that need no plugin. Plugin mappings live with their plugin, in
-- lua/plugins/. The leader scheme is one letter per area:
--
--   <leader>e  explorer (file tree)     <leader>g  git
--   <leader>f  find and files           <leader>c  code (LSP, format)
--   <leader>b  buffers                  <leader>t  tests
--   <leader>m  marks (harpoon)          <leader>u  toggles
--
-- Single keys: <leader>w save all, <leader>q close window,
-- <leader>y / <leader>p system clipboard.

local map = vim.keymap.set

-- Leave insert mode without reaching for Escape.
map("i", "jk", "<Esc>", { desc = "Leave insert mode" })

-- Escape also clears search highlighting.
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })

-- Window movement, same keys as the multiplexer's pane movement.
map("n", "<C-h>", "<C-w>h", { desc = "Window left" })
map("n", "<C-j>", "<C-w>j", { desc = "Window down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window up" })
map("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Save and close.
map("n", "<leader>w", "<cmd>wall<cr>", { desc = "Save all" })
map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Close window" })

-- Buffers.
map("n", "<leader>bd", "<cmd>bdelete<cr>", { desc = "Buffer: close" })
map("n", "<leader>bn", "<cmd>bnext<cr>", { desc = "Buffer: next" })
map("n", "<leader>bp", "<cmd>bprevious<cr>", { desc = "Buffer: previous" })
map("n", "<leader>br", "<cmd>checktime<cr>", { desc = "Buffer: reload changed files" })

-- System clipboard. Plain y and p stay inside Neovim.
map({ "n", "v" }, "<leader>y", '"+y', { desc = "Yank to system clipboard" })
map("n", "<leader>Y", '"+Y', { desc = "Yank line to system clipboard" })
map({ "n", "v" }, "<leader>p", '"+p', { desc = "Paste from system clipboard" })

-- Copy the current file's path.
map("n", "<leader>fy", function()
  local path = vim.fn.expand("%:p")
  vim.fn.setreg("+", path)
  vim.notify("Copied " .. path)
end, { desc = "File: copy absolute path" })

map("n", "<leader>fY", function()
  local path = vim.fn.expand("%:.")
  vim.fn.setreg("+", path)
  vim.notify("Copied " .. path)
end, { desc = "File: copy relative path" })

-- Diagnostics. [d and ]d are built in.
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Code: show diagnostic" })
