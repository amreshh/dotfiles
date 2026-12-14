-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Use the shared Terraform syntax for OpenTofu, including empty .tf files.
vim.filetype.add({
  extension = {
    tf = "terraform",
    tofu = "terraform",
    tofuvars = "terraform-vars",
  },
  filename = {
    [".tofurc"] = "hcl",
    [".terraformrc"] = "hcl",
  },
})

-- CLI validation reads the saved module. Keep it out of nvim-lint's InsertLeave events.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("iac_validation", { clear = true }),
  pattern = { "terraform", "terraform-vars", "opentofu", "opentofu-vars" },
  callback = function(event)
    require("util.iac").attach(event.buf, event.group)
  end,
})

-- Disable auto commenting next line
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("disable_auto_comment", {
    clear = true,
  }),
  callback = function()
    vim.bo.formatoptions = vim.bo.formatoptions:gsub("[ro]", "")
  end,
  desc = "Disable automatic comment continuation",
})
