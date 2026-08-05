return {
  {
    "folke/sidekick.nvim",
    opts = {
      -- disable copilot next edit suggestions
      nes = {
        enabled = false,
      },
      cli = {
        mux = {
          enabled = true,
          backend = "tmux",
        },
      },
    },
  },
}
