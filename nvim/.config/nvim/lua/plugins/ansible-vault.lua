return {
  {
    "19bischof/nvim-ansible-vault",
    config = function()
      require("ansible-vault").setup({
        vault_executable = "/usr/bin/ansible-vault",
      })
    end,
  },
}
