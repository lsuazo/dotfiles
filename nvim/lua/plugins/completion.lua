-- Completion menu. Tab and Shift-Tab move through it, Enter accepts.
return {
  "saghen/blink.cmp",
  version = "1.*", -- release tags ship a prebuilt matcher, so no Rust toolchain
  lazy = false,
  dependencies = { "rafamadriz/friendly-snippets" },
  opts = {
    keymap = {
      preset = "enter",
      ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
      ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
    },
    completion = {
      documentation = { auto_show = true, window = { border = "rounded" } },
      menu = { border = "rounded" },
    },
    sources = { default = { "lsp", "path", "snippets", "buffer" } },
  },
}
