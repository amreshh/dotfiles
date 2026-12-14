return {
  dir = vim.fn.expand("~/projects/nvim/ansible-vault"),
  cmd = "Vault",
  opts = {},
  keys = {
    { "<leader>va", "<cmd>Vault<cr>", desc = "Vault Action" },
    { "<leader>ve", "<cmd>Vault encrypt<cr>", desc = "Encrypt YAML Value" },
    { "<leader>ve", ":Vault encrypt<cr>", mode = "x", desc = "Encrypt YAML Entry" },
    { "<leader>vE", "<cmd>Vault encrypt-file<cr>", desc = "Encrypt File" },
    { "<leader>vv", "<cmd>Vault view<cr>", desc = "View Vault" },
    { "<leader>vi", "<cmd>Vault info<cr>", desc = "Vault Info" },
    { "<leader>vs", "<cmd>Vault pick<cr>", desc = "Select Vault Identity" },
    { "<leader>vr", "<cmd>Vault rekey<cr>", desc = "Rekey Vault" },
  },
}
