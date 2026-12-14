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
        tofu_ls = {
          init_options = {
            experimentalFeatures = {
              validateOnSave = true,
              prefillRequiredFields = false,
            },
          },
        },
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
