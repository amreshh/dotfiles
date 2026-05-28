local is_wsl = vim.env.WSL_DISTRO_NAME ~= nil

return {
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = is_wsl and "tokyonight-storm" or "tokyonight-night",
    },
  },
}
