-- A persistent file tree in a sidebar, in the spirit of NERDTree.
-- Inside the tree: Enter opens, a adds, d deletes, r renames, ? lists keys.
return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  lazy = false, -- so `nvim some/dir` opens the tree
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons",
    "MunifTanjim/nui.nvim",
  },
  keys = {
    { "<leader>e", "<cmd>Neotree toggle<cr>", desc = "Explorer: toggle tree" },
    { "<leader>E", "<cmd>Neotree reveal<cr>", desc = "Explorer: show current file" },
    { "<F2>", "<cmd>Neotree toggle<cr>", desc = "Explorer: toggle tree" },
  },
  opts = {
    close_if_last_window = true,
    window = { width = 32 },
    filesystem = {
      follow_current_file = { enabled = true },
      use_libuv_file_watcher = true, -- show files agents create, as they appear
      filtered_items = { hide_dotfiles = false, hide_gitignored = true },
    },
  },
}
