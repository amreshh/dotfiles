return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = {
        virtual_text = false,
        virtual_lines = true,
      },
      servers = {
        -- Prevent Mason from auto-enabling previously installed Terraform tools.
        terraformls = false,
        tflint = false,
        tofu_ls = {},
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
