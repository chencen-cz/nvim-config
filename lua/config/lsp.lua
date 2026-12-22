-- Native Neovim 0.13 LSP configuration (vim.lsp.config + vim.lsp.enable)

local M = {}

-- Diagnostics appearance
vim.diagnostic.config({
  severity_sort = true,
  underline = true,
  update_in_insert = false,
  virtual_text = {
    spacing = 2,
    prefix = "●",
    source = "if_many",
  },
  float = {
    border = "rounded",
    source = "if_many",
  },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = "",
      [vim.diagnostic.severity.WARN] = "",
      [vim.diagnostic.severity.INFO] = "",
      [vim.diagnostic.severity.HINT] = "󰌵",
    },
  },
})

-- Helper: switch between C/C++ source and header via clangd
function M.switch_source_header(bufnr)
  bufnr = bufnr or 0
  local clients = vim.lsp.get_clients({ bufnr = bufnr, name = "clangd" })
  if #clients == 0 then
    vim.notify("clangd is not attached to this buffer", vim.log.levels.WARN)
    return
  end
  local params = vim.lsp.util.make_text_document_params(bufnr)
  clients[1]:request("textDocument/switchSourceHeader", params, function(err, result)
    if err then
      vim.notify("switchSourceHeader failed: " .. tostring(err.message or err), vim.log.levels.ERROR)
      return
    end
    if not result or result == "" then
      vim.notify("Corresponding source/header file not found", vim.log.levels.INFO)
      return
    end
    vim.cmd.edit(vim.uri_to_fname(result))
  end, bufnr)
end

-- Attach keymaps when any LSP connects
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
  callback = function(ev)
    local buf = ev.buf
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = "LSP: " .. desc })
    end

    local ok_fzf, fzf = pcall(require, "fzf-lua")
    if ok_fzf then
      map("n", "gd", fzf.lsp_definitions, "Go to definition")
      map("n", "gr", fzf.lsp_references, "Find references")
      map("n", "gi", fzf.lsp_implementations, "Go to implementation")
      map("n", "gt", fzf.lsp_typedefs, "Go to type definition")
      map("n", "<leader>fs", fzf.lsp_document_symbols, "Document symbols")
      map("n", "<leader>fS", fzf.lsp_workspace_symbols, "Workspace symbols")
    else
      map("n", "gd", vim.lsp.buf.definition, "Go to definition")
      map("n", "gr", vim.lsp.buf.references, "Find references")
      map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
      map("n", "gt", vim.lsp.buf.type_definition, "Go to type definition")
    end

    map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
    map("n", "K", function()
      vim.lsp.buf.hover({ border = "rounded" })
    end, "Hover documentation")
    map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")

    if client and client.name == "clangd" then
      map("n", "gs", function()
        M.switch_source_header(buf)
      end, "Switch source/header (.c <-> .h)")
    end
  end,
})

-- Merge blink.cmp capabilities if available
local capabilities = vim.lsp.protocol.make_client_capabilities()
local ok_blink, blink = pcall(require, "blink.cmp")
if ok_blink and blink.get_lsp_capabilities then
  capabilities = blink.get_lsp_capabilities(capabilities)
end

vim.lsp.config("*", {
  capabilities = capabilities,
})

-- Locate clangd (PATH -> vim.g.llvm_bin / $NVIM_LLVM_BIN)
local function find_clangd()
  if vim.fn.executable("clangd") == 1 then
    return "clangd"
  end
  local llvm_bin = vim.g.llvm_bin or vim.env.NVIM_LLVM_BIN
  if llvm_bin and llvm_bin ~= "" then
    local exe = vim.fn.has("win32") == 1 and "clangd.exe" or "clangd"
    local candidate = vim.fs.joinpath(llvm_bin, exe)
    if vim.fn.executable(candidate) == 1 then
      return candidate
    end
  end
  return "clangd"
end

vim.lsp.config("clangd", {
  cmd = {
    find_clangd(),
    "--background-index",
    "--background-index-priority=low",
    "--clang-tidy=false",
    "--header-insertion=never",
    "--completion-style=detailed",
    "--pch-storage=memory",
  },
  filetypes = { "c", "cpp", "objc", "objcpp", "cuda" },
  root_markers = { ".clangd", "compile_commands.json", "compile_flags.txt", ".git" },
})

vim.lsp.config("rust_analyzer", {
  cmd = { "rust-analyzer" },
  filetypes = { "rust" },
  root_markers = { "Cargo.toml", ".git" },
  settings = {
    ["rust-analyzer"] = {
      check = { command = "check" },
    },
  },
})

vim.lsp.config("pyright", {
  cmd = { vim.fn.has("win32") == 1 and "pyright-langserver.cmd" or "pyright-langserver", "--stdio" },
  filetypes = { "python" },
  root_markers = { "pyproject.toml", "setup.py", "setup.cfg", "requirements.txt", ".git" },
  settings = {
    python = {
      analysis = {
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = "openFilesOnly",
      },
    },
  },
})

vim.lsp.enable({ "clangd", "rust_analyzer", "pyright" })

return M
