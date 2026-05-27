return {
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters_by_ft = {
        json = { "biome" },
        jsonc = { "biome" },
      },
      formatters = {
        biome = {
          -- This tells conform to run biome even if no biome.json is found
          require_cwd = false,
        },
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        yamlls = {
          settings = {
            yaml = {
              format = {
                enable = true,
                printWidth = 200,
              },
            },
          },
        },
      },
    },
  },
}
