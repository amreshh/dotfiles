local is_wsl = vim.fn.has("wsl") == 1

return {
  {
    "folke/tokyonight.nvim",
    opts = { style = "storm" },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = is_wsl and "tokyonight-storm" or "tokyonight-night",
    },
  },
}
