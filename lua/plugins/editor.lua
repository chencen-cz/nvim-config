return {
  {
    "ibhagwan/fzf-lua",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<leader>ff", function() require("fzf-lua").files() end, desc = "Find files" },
      { "<leader>fF", function() require("fzf-lua").files({ no_ignore = true }) end, desc = "Find ALL files (incl. gitignored)" },
      { "<leader>fg", function() require("fzf-lua").live_grep() end, desc = "Live grep" },
      { "<leader>fw", function() require("fzf-lua").grep_cword() end, desc = "Grep word under cursor" },
      { "<leader>fb", function() require("fzf-lua").buffers() end, desc = "Find buffers" },
      { "<leader>fr", function() require("fzf-lua").oldfiles() end, desc = "Recent files" },
      { "<leader>fh", function() require("fzf-lua").helptags() end, desc = "Help tags" },
      { "<leader>fk", function() require("fzf-lua").keymaps() end, desc = "Keymaps" },
      { "<leader>fq", function() require("fzf-lua").quickfix() end, desc = "Quickfix list" },
      { "<leader>fd", function() require("fzf-lua").diagnostics_workspace() end, desc = "Workspace diagnostics" },
      { "<leader>f/", function() require("fzf-lua").blines() end, desc = "Search in current buffer" },
    },
    opts = {
      "default-title",
      winopts = {
        height = 0.85,
        width = 0.88,
        preview = { layout = "flex", flip_columns = 120 },
      },
      files = {
        fd_opts = "--color=never --type f --hidden --follow --exclude .git",
      },
      grep = {
        rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 -e",
      },
    },
  },

  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons",
      "MunifTanjim/nui.nvim",
    },
    keys = {
      { "<leader>e", "<cmd>Neotree toggle reveal<CR>", desc = "Toggle file explorer" },
    },
    opts = {
      close_if_last_window = true,
      enable_git_status = false, -- Avoid 200ms+ git.exe stalls on large Windows repos
      enable_diagnostics = false,
      filesystem = {
        follow_current_file = { enabled = true },
        use_libuv_file_watcher = false, -- Safer on large Windows repos
        filtered_items = {
          visible = false,
          hide_dotfiles = false,
          hide_gitignored = false,
          never_show = { ".git", ".cache" },
        },
      },
      window = {
        width = 34,
        mappings = {
          -- Free <Space> so <leader> (e.g. <leader>e) and which-key work inside neo-tree
          ["<space>"] = "none",
        },
      },
    },
  },

  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      update_debounce = 300,
      max_file_length = 10000,
      signs = {
        add = { text = "▎" },
        change = { text = "▎" },
        delete = { text = "" },
        topdelete = { text = "" },
        changedelete = { text = "▎" },
      },
      on_attach = function(bufnr)
        local gs = package.loaded.gitsigns
        local map = function(mode, l, r, desc)
          vim.keymap.set(mode, l, r, { buffer = bufnr, desc = "Git: " .. desc })
        end
        map("n", "]h", gs.next_hunk, "Next hunk")
        map("n", "[h", gs.prev_hunk, "Previous hunk")
        map("n", "<leader>hp", gs.preview_hunk, "Preview hunk")
        map("n", "<leader>hb", function() gs.blame_line({ full = true }) end, "Blame line")
        map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
        map("n", "<leader>hs", gs.stage_hunk, "Stage hunk")
      end,
    },
  },

  { "tpope/vim-sleuth", event = { "BufReadPre", "BufNewFile" } },

  {
    "echasnovski/mini.pairs",
    event = "InsertEnter",
    opts = {},
  },

  {
    "echasnovski/mini.surround",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      -- Use gz prefix so normal-mode 's' has zero keymap ambiguity delay
      mappings = {
        add = "gza",
        delete = "gzd",
        find = "gzf",
        find_left = "gzF",
        highlight = "gzh",
        replace = "gzr",
        update_n_lines = "gzn",
      },
    },
  },

  {
    "stevearc/aerial.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<leader>o", "<cmd>AerialToggle!<CR>", desc = "Toggle symbol outline" },
      {
        "<leader>fs",
        function()
          require("aerial").fzf_lua_picker()
        end,
        desc = "Document symbols (aerial/treesitter fallback)",
      },
    },
    opts = {
      backends = { "lsp", "treesitter" },
      filter_kind = false, -- Show variables, constants, fields, functions, structs, etc.
      layout = { min_width = 30, default_direction = "prefer_right" },
      attach_mode = "global",
    },
  },
}
