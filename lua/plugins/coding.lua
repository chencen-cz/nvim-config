local function find_clang_format()
  if vim.fn.executable("clang-format") == 1 then
    return "clang-format"
  end
  local llvm_bin = vim.g.llvm_bin or vim.env.NVIM_LLVM_BIN
  if llvm_bin and llvm_bin ~= "" then
    local exe = vim.fn.has("win32") == 1 and "clang-format.exe" or "clang-format"
    local candidate = vim.fs.joinpath(llvm_bin, exe)
    if vim.fn.executable(candidate) == 1 then
      return candidate
    end
  end
  return "clang-format"
end

return {
  {
    "saghen/blink.cmp",
    version = "1.*",
    event = "InsertEnter",
    opts = {
      keymap = {
        preset = "default",
        ["<CR>"] = { "accept", "fallback" },
        ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      },
      appearance = {
        nerd_font_variant = "mono",
      },
      completion = {
        documentation = { auto_show = true, auto_show_delay_ms = 200 },
        menu = { border = "rounded" },
      },
      signature = { enabled = true },
      sources = {
        default = { "lsp", "path", "snippets", "buffer" },
      },
      fuzzy = {
        implementation = "prefer_rust_with_warning",
      },
    },
  },

  {
    "stevearc/conform.nvim",
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_format = "fallback" })
        end,
        mode = { "n", "v" },
        desc = "Format buffer or selection",
      },
    },
    opts = {
      -- Intentionally NO format_on_save to avoid noisy diffs on MCAL / legacy embedded C
      format_on_save = false,
      formatters_by_ft = {
        c = { "clang_format" },
        cpp = { "clang_format" },
      },
      formatters = {
        clang_format = {
          command = find_clang_format(),
        },
      },
    },
  },

  {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    config = function()
      -- Prepend user-configured LLVM bin directory if provided (via lua/local.lua or $NVIM_LLVM_BIN)
      local llvm_bin = vim.g.llvm_bin or vim.env.NVIM_LLVM_BIN
      if llvm_bin and llvm_bin ~= "" and vim.fn.isdirectory(llvm_bin) == 1 then
        local sep = vim.fn.has("win32") == 1 and ";" or ":"
        if not string.find(vim.env.PATH or "", llvm_bin, 1, true) then
          vim.env.PATH = llvm_bin .. sep .. (vim.env.PATH or "")
        end
      end

      -- Support both new nvim-treesitter (main) and legacy (master) APIs safely
      local ok_new, ts = pcall(require, "nvim-treesitter")
      if ok_new and type(ts.setup) == "function" then
        pcall(ts.setup, {})
      end

      -- Always enable Neovim's built-in treesitter highlighting when a parser is installed
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_treesitter_start", { clear = true }),
        pattern = { "c", "cpp", "rust", "lua", "python", "ruby", "make", "yaml", "json", "bash", "markdown", "cmake" },
        callback = function(ev)
          pcall(vim.treesitter.start, ev.buf)
        end,
      })
    end,
  },
}
