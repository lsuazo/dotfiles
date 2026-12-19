local group = vim.api.nvim_create_augroup("dotfiles", { clear = true })

-- Check for files changed on disk whenever attention returns to a buffer.
-- With 'autoread' set, unmodified buffers reload silently.
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold", "TermLeave" }, {
  group = group,
  callback = function()
    if vim.fn.mode() ~= "c" and vim.fn.getcmdwintype() == "" then
      vim.cmd("checktime")
    end
  end,
})

-- Say so when a buffer was reloaded, so an agent's edit is never a surprise.
vim.api.nvim_create_autocmd("FileChangedShellPost", {
  group = group,
  callback = function(args)
    vim.notify("Reloaded from disk: " .. vim.fn.fnamemodify(args.file, ":."))
  end,
})

-- Flash the yanked text.
vim.api.nvim_create_autocmd("TextYankPost", {
  group = group,
  callback = function()
    vim.hl.on_yank()
  end,
})
