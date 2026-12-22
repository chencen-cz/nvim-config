return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    opts = {
      flavour = "mocha",
      integrations = {
        aerial = true,
        blink_cmp = true,
        fzf = true,
        gitsigns = true,
        indent_blankline = { enabled = true },
        neotree = true,
        treesitter = true,
        which_key = true,
      },
    },
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")
    end,
  },

  { "nvim-tree/nvim-web-devicons", lazy = true },

  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = function()
      local function clangd_db()
        if vim.g.clangd_db_label then
          return "󰙱 " .. vim.g.clangd_db_label
        end
        return ""
      end

      local function git_branch()
        local head = vim.b.gitsigns_head
        return (head and head ~= "") and (" " .. head) or ""
      end

      local function git_diff_source()
        local gitsigns = vim.b.gitsigns_status_dict
        if gitsigns then
          return {
            added = gitsigns.added,
            modified = gitsigns.changed,
            removed = gitsigns.removed,
          }
        end
      end

      return {
        options = {
          theme = "auto",
          globalstatus = true,
          component_separators = { left = "│", right = "│" },
          section_separators = { left = "", right = "" },
          refresh = {
            statusline = 300,
            tabline = 500,
            winbar = 500,
          },
        },
        sections = {
          lualine_a = { "mode" },
          lualine_b = { git_branch, { "diff", source = git_diff_source }, "diagnostics" },
          lualine_c = { { "filename", path = 1 } },
          lualine_x = { clangd_db, "encoding", "fileformat", "filetype" },
          lualine_y = { "progress" },
          lualine_z = { "location" },
        },
      }
    end,
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    keys = {
      {
        "<leader>?",
        function()
          require("which-key").show({ global = true })
        end,
        desc = "Show all keymaps (which-key)",
      },
    },
    opts = {
      preset = "modern",
      delay = 150,
      -- Use <auto> for reliable re-attach across window/sidebar switches (e.g. aerial, neo-tree),
      -- while disabling noisy built-in presets so normal motions stay instant.
      triggers = {
        { "<auto>", mode = "nx" },
      },
      plugins = {
        marks = false,
        registers = false,
        spelling = { enabled = false },
        presets = {
          operators = false,
          motions = false,
          text_objects = false,
          windows = true,
          nav = false,
          z = false,
          g = false,
        },
      },
      spec = {
        { "<leader>b", group = "Buffer" },
        { "<leader>c", group = "Code / Clangd" },
        { "<leader>d", group = "Diagnostics" },
        { "<leader>f", group = "Find (fzf)" },
        { "<leader>g", group = "Git" },
        { "<leader>h", group = "Git Hunks" },
        { "<leader>q", group = "Quickfix / Quit" },
        { "<leader>r", group = "Refactor / Rename" },
        { "<leader>t", group = "Tasks / Tests" },
      },
    },
  },

  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    opts = {
      indent = { char = "│" },
      scope = { enabled = false },
    },
  },
}
