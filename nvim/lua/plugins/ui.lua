return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("catppuccin")
    end,
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = { options = { theme = "auto", globalstatus = true } },
  },
  {
    -- Shows the available keys after pressing <leader>, so the scheme is
    -- discoverable without a cheat sheet.
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      spec = {
        { "<leader>b", group = "buffers" },
        { "<leader>c", group = "code" },
        { "<leader>f", group = "find / files" },
        { "<leader>g", group = "git" },
        { "<leader>m", group = "marks" },
        { "<leader>t", group = "tests" },
        { "<leader>u", group = "toggles" },
      },
    },
  },
}
