-- Syntax highlighting and indentation from tree-sitter parsers.
-- Parsers are compiled on the machine, which needs the `tree-sitter` CLI and
-- a C compiler. Without the CLI, Neovim falls back to regex highlighting.
local languages = {
  "bash",
  "c",
  "cpp",
  "json",
  "lua",
  "markdown",
  "markdown_inline",
  "python",
  "toml",
  "vim",
  "vimdoc",
  "yaml",
}

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    if vim.fn.executable("tree-sitter") == 1 then
      require("nvim-treesitter").install(languages)
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("dotfiles_treesitter", { clear = true }),
      callback = function(args)
        -- Fails quietly when no parser is installed for this filetype.
        if pcall(vim.treesitter.start, args.buf) then
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}
