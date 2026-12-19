-- Formatting. Python: isort then black (88 columns, black's default).
-- Runs on save; <leader>uf turns that off and on.
return {
  "stevearc/conform.nvim",
  event = "BufWritePre",
  cmd = "ConformInfo",
  keys = {
    {
      "<leader>cf",
      function()
        require("conform").format({ async = true, lsp_format = "fallback" })
      end,
      mode = { "n", "v" },
      desc = "Code: format",
    },
    {
      "<leader>uf",
      function()
        vim.g.disable_autoformat = not vim.g.disable_autoformat
        vim.notify("Format on save: " .. (vim.g.disable_autoformat and "off" or "on"))
      end,
      desc = "Toggle: format on save",
    },
  },
  opts = {
    formatters_by_ft = {
      python = { "isort", "black" },
      lua = { "stylua" },
    },
    formatters = {
      -- Keep isort's output compatible with black.
      isort = { prepend_args = { "--profile", "black" } },
    },
    format_on_save = function()
      if vim.g.disable_autoformat then
        return nil
      end
      return { timeout_ms = 2000, lsp_format = "fallback" }
    end,
  },
}
