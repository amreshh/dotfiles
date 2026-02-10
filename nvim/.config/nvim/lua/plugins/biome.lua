return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        biome = {
          -- Biome naturally supports json, jsonc, javascript, typescript, etc.
          -- It will look for biome.json to activate.
        },
      },
    },
  },
}
