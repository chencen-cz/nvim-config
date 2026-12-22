# nvim-config

Lightweight, modular Neovim (v0.13+) configuration focused on **C/C++ (embedded & systems)**, **Rust**, and **Python** development, tuned for fast startup and snappy editing on Windows (and works out of the box on Linux/macOS).

## Highlights

- **Native Neovim 0.13 LSP** (`vim.lsp.config` / `vim.lsp.enable`): `clangd`, `rust-analyzer`, `pyright`
- **Fast Search & Navigation**: `fzf-lua` (`rg` + `fd` + `fzf`), `neo-tree.nvim`, `aerial.nvim` (symbol outline including variables/constants)
- **Modern Completion & Formatting**: `blink.cmp`, `conform.nvim` (manual `<leader>cf`, no surprise format-on-save diffs on legacy codebases)
- **UI & Git**: `catppuccin` (Mocha), `lualine.nvim`, `which-key.nvim`, `gitsigns.nvim`, `toggleterm.nvim` (`lazygit`)
- **Large-Repo Performance**: large-file fast path (>200KB), non-blocking git status in statusline/tree, `ttimeoutlen = 10`
- **Zero-friction Portability**: clone & run on any project; optional machine-local `lua/local.lua` (gitignored) and project-local `.nvim.lua` (`exrc`)

## Prerequisites

- **Neovim** >= 0.11 (tested on `v0.13.0`)
- **Git**, **ripgrep (`rg`)**, **fd**, **fzf**, **Nerd Font** (e.g. JetBrainsMono Nerd Font)
- Optional tools (for full features):
  - `clangd` & `clang-format` (C/C++)
  - `rust-analyzer` (`rustup component add rust-analyzer`)
  - `pyright` (`npm i -g pyright`)
  - `lazygit`

## Installation

### Windows (PowerShell)
```powershell
git clone git@github.com:chencen-cz/nvim-config.git "$env:LOCALAPPDATA\nvim"
nvim
```

### Linux / macOS
```bash
git clone git@github.com:chencen-cz/nvim-config.git ~/.config/nvim
nvim
```

### Optional: Custom LLVM Path (when not on `PATH`)
Either set environment variable `NVIM_LLVM_BIN`, or create a gitignored `lua/local.lua`:
```lua
vim.g.llvm_bin = [[C:\path\to\llvm\bin]]
```

### Optional: Project-Specific `.nvim.lua`
For multi-target C/C++ repos with multiple `compile_commands.json` files or custom build tasks, copy `examples/.nvim.lua.example` to your repository root as `.nvim.lua` and run `:trust` once.

## Structure

```text
.
├── init.lua
├── lua/
│   ├── config/
│   │   ├── options.lua      # Editor defaults, exrc, Windows shell
│   │   ├── keymaps.lua      # Core keymaps & Quickfix navigation
│   │   ├── autocmds.lua     # Highlight yank, restore cursor, large-file guard
│   │   ├── lazy.lua         # lazy.nvim bootstrap
│   │   ├── lsp.lua          # Native vim.lsp.config (clangd, rust_analyzer, pyright)
│   │   └── tasks.lua        # Async build/test runner with Quickfix integration
│   ├── plugins/
│   │   ├── ui.lua           # catppuccin, lualine, which-key, indent-blankline
│   │   ├── editor.lua       # fzf-lua, neo-tree, gitsigns, aerial, sleuth, mini.*
│   │   ├── coding.lua       # blink.cmp, conform, nvim-treesitter
│   │   └── tools.lua        # toggleterm + lazygit float
│   └── local.lua            # (gitignored) machine-local overrides
└── examples/
    └── .nvim.lua.example    # Template for multi-target embedded C/C++ repos
```

## Keymaps (`<leader>` = `<Space>`)

| Category | Keymap | Action |
|---|---|---|
| **Files & Search** | `<leader>ff` / `<leader>fF` | Find files / Find ALL files (incl. gitignored) |
| | `<leader>fg` / `<leader>fw` | Live grep / Grep word under cursor |
| | `<leader>f/` / `<leader>fb` | Search in buffer / Switch buffer |
| | `<leader>fs` / `<leader>fS` | Document symbols / Workspace symbols |
| **Sidebars** | `<leader>e` / `<leader>o` | File tree (`neo-tree`) / Symbol outline (`aerial`) |
| **LSP & C/C++** | `gd` / `gr` / `gi` / `K` | Definition / References / Implementation / Hover |
| | `<C-o>` / `<C-i>` | Jump back / Jump forward |
| | `gs` | Switch C/C++ source & header (`.c` ↔ `.h`) |
| | `<leader>rn` / `<leader>ca` | Rename symbol / Code action |
| | `<leader>cf` | Format buffer or visual selection (`clang-format`) |
| **Diagnostics & QF** | `[d` / `]d` / `<leader>dd` | Prev/next diagnostic / Line diagnostic float |
| | `[q` / `]q` / `<leader>qo` | Prev/next quickfix / Open quickfix list |
| **Git & Terminal** | `<leader>gg` / `<C-\>` | `lazygit` float / Toggle bottom terminal |
| | `]h` / `[h` / `<leader>hp` | Next/prev git hunk / Preview hunk |
| **Help** | `<leader>?` / `<leader>fk` | Show `which-key` / Search all keymaps |
