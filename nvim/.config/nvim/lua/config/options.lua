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

-- Disable auto commenting next line
vim.api.nvim_create_autocmd("FileType", {
  callback = function()
    vim.opt_local.formatoptions:remove({ "c", "r", "o" })
  end,
  desc = "Disable new line comment",
})

-- Set cursor to block in all modes
vim.opt.guicursor = "n-v-i-c:block-cursor"

-- Enable virtual lines
vim.diagnostic.config({
  virtual_lines = true,
})

-- Enable gui pinentry so it wont mess up nvim gui
vim.env.PINENTRY_USER_DATA = "gui"
