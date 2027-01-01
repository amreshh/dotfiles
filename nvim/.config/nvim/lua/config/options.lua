-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- Disable mouse
vim.opt.mouse = ""

-- Convert tab characters to spaces and set the width to 2 spaces
-- vim.opt.tabstop = 2
-- vim.opt.shiftwidth = 2
-- vim.opt.softtabstop = 2
-- vim.opt.expandtab = false

-- Set cursor to block in all modes
vim.opt.guicursor = "n-v-i-c:block-cursor"

vim.g.lazyvim_lua_lsp = "emmylua_ls"
