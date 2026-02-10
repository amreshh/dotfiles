return {
  -- 1. LSP Configuration: Enable hyprls
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        hyprls = {},
      },
    },
  },

  -- 2. Syntax Highlighting: Ensure treesitter parser is installed
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      if type(opts.ensure_installed) == "table" then
        vim.list_extend(opts.ensure_installed, { "hyprlang" })
      end
    end,
  },

  -- 3. Filetype Detection: Force .conf files in /hypr/ to be 'hyprlang'
  {
    "neovim/nvim-lspconfig",
    init = function()
      vim.filetype.add({
        pattern = {
          -- Detects any .conf file inside a 'hypr' directory
          [".*/hypr/.*%.conf"] = "hyprlang",
        },
      })
    end,
  },

  -- 4. Formatting: Custom formatter using Neovim's built-in indent (gg=G)
  {
    "stevearc/conform.nvim",
    opts = function(_, opts)
      -- Define the custom formatter using a Lua function for better performance
      opts.formatters.hyprindent = {
        meta = {
          description = "Neovim internal indentation",
        },
        format = function(bufnr)
          -- Save cursor position
          local view = vim.fn.winsaveview()
          -- Use built-in indentation
          vim.api.nvim_buf_call(bufnr, function()
            vim.cmd("normal! gg=G")
          end)
          -- Restore cursor position
          vim.fn.winrestview(view)
        end,
      }

      -- Assign it to hyprlang files
      opts.formatters_by_ft.hyprlang = { "hyprindent" }
    end,
  },
}
