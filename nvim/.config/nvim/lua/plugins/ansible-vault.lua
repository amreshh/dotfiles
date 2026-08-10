return {
  {
    "19bischof/nvim-ansible-vault",
    cmd = { "AnsibleVaultAccess", "AnsibleVaultEncryptFile", "AnsibleVaultEncryptInline" },
    -- vault_executable defaults to "ansible-vault" and is resolved from $PATH
    opts = {},
  },
}
