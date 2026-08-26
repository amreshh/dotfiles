return {
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = { "tofu-ls" },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        terraformls = false,
        tflint = false,
        tofu_ls = {
          init_options = {
            experimentalFeatures = {
              validateOnSave = true,
              prefillRequiredFields = false,
            },
          },
        },
      },
    },
  },
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      opts.linters_by_ft = opts.linters_by_ft or {}
      opts.linters_by_ft.terraform = {}
      opts.linters_by_ft.tf = {}
      opts.linters_by_ft["terraform-vars"] = {}
    end,
  },
}
