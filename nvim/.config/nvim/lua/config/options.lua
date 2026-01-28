-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- disable mouse
vim.opt.mouse = ""

-- convert tab characters to spaces, and set the width to 2 spaces
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true

-- disable auto commenting next line
vim.api.nvim_create_autocmd("BufEnter", {
  callback = function()
    vim.opt.formatoptions:remove({ "c", "r", "o" })
  end,
  desc = "Disable new line comment",
})

-- set cursor to block in all modes
vim.opt.guicursor = "n-v-i-c:block-cursor"

vim.diagnostic.config({
  virtual_lines = true,
})
