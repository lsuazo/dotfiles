-- Language servers. Mason downloads the servers and tools listed here into
-- Neovim's data directory, so a new machine needs no manual setup.
return {
  { "mason-org/mason.nvim", opts = {} },
  {
    -- Installs the listed servers and enables every server Mason installed.
    "mason-org/mason-lspconfig.nvim",
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig" },
    opts = { ensure_installed = { "lua_ls", "pyright" } },
  },
  {
    -- Formatters used by lua/plugins/format.lua.
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    opts = { ensure_installed = { "black", "isort", "stylua" } },
  },
  {
    "neovim/nvim-lspconfig",
    lazy = false,
    config = function()
      -- clangd comes from the system (Xcode tools or a distro package), since
      -- Mason has no build for every platform.
      if vim.fn.executable("clangd") == 1 then
        vim.lsp.enable("clangd")
      end

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("dotfiles_lsp", { clear = true }),
        callback = function(args)
          local function map(keys, action, desc)
            vim.keymap.set("n", keys, action, { buffer = args.buf, desc = desc })
          end

          -- K (hover) is built in.
          map("gd", vim.lsp.buf.definition, "Go to definition")
          map("gr", vim.lsp.buf.references, "List references")
          map("gi", vim.lsp.buf.implementation, "Go to implementation")
          map("<leader>cr", vim.lsp.buf.rename, "Code: rename symbol")
          map("<leader>cs", "<cmd>Telescope lsp_document_symbols<cr>", "Code: symbols in file")
          vim.keymap.set(
            { "n", "v" },
            "<leader>ca",
            vim.lsp.buf.code_action,
            { buffer = args.buf, desc = "Code: action" }
          )
        end,
      })
    end,
  },
}
