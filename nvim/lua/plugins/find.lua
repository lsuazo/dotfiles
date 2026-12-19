-- Fuzzy finding. Needs ripgrep for <leader>fg and <leader>fw.
return {
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-telescope/telescope-ui-select.nvim",
    },
    cmd = "Telescope",
    keys = {
      { "<leader>ff", "<cmd>Telescope find_files<cr>", desc = "Find: files" },
      { "<leader>fg", "<cmd>Telescope live_grep<cr>", desc = "Find: text (grep)" },
      { "<leader>fw", "<cmd>Telescope grep_string<cr>", desc = "Find: word under cursor" },
      { "<leader>fb", "<cmd>Telescope buffers<cr>", desc = "Find: open buffers" },
      { "<leader>fr", "<cmd>Telescope oldfiles<cr>", desc = "Find: recent files" },
      { "<leader>fh", "<cmd>Telescope help_tags<cr>", desc = "Find: help" },
      { "<leader>fk", "<cmd>Telescope keymaps<cr>", desc = "Find: keymaps" },
      { "<leader>gs", "<cmd>Telescope git_status<cr>", desc = "Git: changed files" },
    },
    config = function()
      local telescope = require("telescope")
      telescope.setup({
        extensions = {
          ["ui-select"] = { require("telescope.themes").get_dropdown({}) },
        },
      })
      telescope.load_extension("ui-select")
    end,
  },
}
