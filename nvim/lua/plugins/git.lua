-- Reviewing changes, which is most of the job when agents write the code.
return {
  {
    -- Change markers in the gutter, and actions on the hunk under the cursor.
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      on_attach = function(buffer)
        local gitsigns = require("gitsigns")

        local function map(mode, keys, action, desc)
          vim.keymap.set(mode, keys, action, { buffer = buffer, desc = desc })
        end

        map("n", "]h", function()
          gitsigns.nav_hunk("next")
        end, "Next change")
        map("n", "[h", function()
          gitsigns.nav_hunk("prev")
        end, "Previous change")
        map("n", "<leader>gp", gitsigns.preview_hunk, "Git: preview change")
        map("n", "<leader>ga", gitsigns.stage_hunk, "Git: stage change")
        map("n", "<leader>gr", gitsigns.reset_hunk, "Git: discard change")
        map("n", "<leader>gb", function()
          gitsigns.blame_line({ full = true })
        end, "Git: blame line")
      end,
    },
  },
  {
    -- Full-screen review of a working tree, a branch or a file's history.
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
    keys = {
      { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Git: review uncommitted changes" },
      { "<leader>gm", "<cmd>DiffviewOpen main...HEAD<cr>", desc = "Git: review branch against main" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "Git: history of this file" },
      { "<leader>gq", "<cmd>DiffviewClose<cr>", desc = "Git: close review" },
    },
  },
}
