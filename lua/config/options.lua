local opt = vim.opt

-- Line numbers & UI
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.termguicolors = true
opt.showmode = false
opt.laststatus = 3
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
opt.fillchars = { eob = " " }

-- Indentation defaults (vim-sleuth auto-detects per file)
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.softtabstop = 4
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true
opt.inccommand = "split"

-- Splits
opt.splitright = true
opt.splitbelow = true

-- Clipboard, undo, swap
opt.clipboard = "unnamedplus"
opt.undofile = true
opt.swapfile = false
opt.backup = false
opt.updatetime = 300
opt.timeoutlen = 400
opt.ttimeoutlen = 10
opt.synmaxcol = 300
opt.confirm = true

-- Line endings: preserve existing file format on Windows (critical for MCAL/embedded files)
opt.fileformats = { "unix", "dos" }
opt.fixendofline = false

-- Project-local .nvim.lua support (Neovim prompts once per file via :trust)
opt.exrc = true
opt.secure = true

-- Completion UI
opt.completeopt = { "menu", "menuone", "noselect" }
opt.pumheight = 12

-- Windows-friendly shell for internal commands
if vim.fn.has("win32") == 1 then
  if vim.fn.executable("pwsh") == 1 then
    opt.shell = "pwsh"
    opt.shellcmdflag = "-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command"
    opt.shellquote = ""
    opt.shellxquote = ""
  end
end
