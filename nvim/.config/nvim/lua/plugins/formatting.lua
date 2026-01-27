return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        -- Tell LazyVim to use "biome" for these filetypes
        json = { "biome" },
        jsonc = { "biome" },

        -- Optional: You can also use biome for javascript/typescript if you want
        -- javascript = { "biome" },
        -- typescript = { "biome" },
      },
    },
  },
}
