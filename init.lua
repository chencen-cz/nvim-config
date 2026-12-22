-- Entry point for Neovim (v0.13+)
-- Global configuration; machine-specific overrides live in lua/local.lua (gitignored)
-- and project-specific overrides live in <repo>/.nvim.lua (via exrc).

vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Optional machine-local settings (e.g. custom tool paths like vim.g.llvm_bin)
pcall(require, "local")

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.lazy")
require("config.lsp")
