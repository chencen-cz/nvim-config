return {
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    keys = {
      { [[<C-\>]], "<cmd>ToggleTerm<CR>", mode = { "n", "t" }, desc = "Toggle terminal" },
      {
        "<leader>gg",
        function()
          local Terminal = require("toggleterm.terminal").Terminal
          if not _G._lazygit_term then
            _G._lazygit_term = Terminal:new({
              cmd = "lazygit",
              dir = "git_dir",
              direction = "float",
              float_opts = { border = "rounded" },
              hidden = true,
            })
          end
          _G._lazygit_term:toggle()
        end,
        desc = "Lazygit (float)",
      },
    },
    opts = {
      size = 15,
      open_mapping = [[<C-\>]],
      direction = "horizontal",
      shade_terminals = true,
      float_opts = { border = "rounded" },
    },
  },
}
