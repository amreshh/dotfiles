return {
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters = {
        biome = {
          -- This tells conform to run biome even if no biome.json is found
          require_cwd = false,
        },
      },
    },
  },
}
