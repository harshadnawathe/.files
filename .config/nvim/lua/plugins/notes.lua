-- nb notes: snippets and quick notes. Logic lives in lua/notes.lua.
return {
  {
    "folke/which-key.nvim",
    opts = {
      spec = {
        { "<leader>o", group = "notes (nb)", mode = { "n", "x" } },
      },
    },
  },
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>os", function() require("notes").pick() end, desc = "Search snippets" },
      {
        "<leader>oS",
        function() require("notes").save_prompt(vim.api.nvim_buf_get_lines(0, 0, -1, false)) end,
        desc = "Save buffer as snippet",
      },
      {
        "<leader>oS",
        function()
          local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
          vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
          require("notes").save_prompt(lines)
        end,
        mode = "x",
        desc = "Save selection as snippet",
      },
      { "<leader>on", function() require("notes").note_prompt() end, desc = "Quick note" },
    },
  },
}
