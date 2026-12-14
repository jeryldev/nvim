-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
-- vim.g.lazyvim_picker = "fzf"
vim.g.lazyvim_php_lsp = "intelephense"
vim.g.lazyvim_python_lsp = "pyright"
vim.g.lazyvim_python_ruff = "ruff"
vim.g.lazyvim_prettier_needs_config = true

-- Enable autoformat on save (LazyVim default, but explicitly set)
vim.g.autoformat = true

-- Dedicated Neovim Python host (has pynvim) so the python3 provider works in
-- non-Python projects too. pyworks only sets python3_host_prog when it's unset,
-- so this becomes the global fallback; pyworks still switches to a project .venv
-- when you open Python files. Guarded so a missing venv won't error.
local nvim_python = vim.fn.expand("~/.virtualenvs/neovim/bin/python3")
if vim.fn.executable(nvim_python) == 1 then
  vim.g.python3_host_prog = nvim_python
end
