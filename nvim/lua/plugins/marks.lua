-- A short list of pinned files per project, one keystroke each.
return {
  "ThePrimeagen/harpoon",
  branch = "harpoon2",
  dependencies = { "nvim-lua/plenary.nvim" },
  keys = function()
    local function harpoon()
      return require("harpoon")
    end

    local keys = {
      {
        "<leader>ma",
        function()
          harpoon():list():add()
        end,
        desc = "Marks: pin this file",
      },
      {
        "<leader>mm",
        function()
          harpoon().ui:toggle_quick_menu(harpoon():list())
        end,
        desc = "Marks: show pinned files",
      },
    }

    for slot = 1, 4 do
      table.insert(keys, {
        "<leader>" .. slot,
        function()
          harpoon():list():select(slot)
        end,
        desc = "Marks: go to pinned file " .. slot,
      })
    end

    return keys
  end,
  config = function()
    require("harpoon"):setup()
  end,
}
