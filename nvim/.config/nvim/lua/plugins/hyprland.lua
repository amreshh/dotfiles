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
  --    Using the init hook ensures this runs before files are loaded.
  {
    "folke/lazy.nvim", -- Hooking into lazy init for filetype detection
    opts = function()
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
      -- Define the custom formatter
      opts.formatters.hyprindent = {
        meta = {
          description = "Neovim internal indentation",
        },
        -- We launch a headless nvim instance to just format the file
        command = "nvim",
        args = {
          "--headless",
          "-c",
          "set tabstop=2 shiftwidth=2 expandtab", -- Force 2-space indentation
          "-c",
          "normal! gg=G", -- Re-indent the whole file
          "-c",
          "wq", -- Save and quit
          "$FILENAME",
        },
        stdin = false,
      }

      -- Assign it to hyprlang files
      opts.formatters_by_ft.hyprlang = { "hyprindent" }
    end,
  },
}
