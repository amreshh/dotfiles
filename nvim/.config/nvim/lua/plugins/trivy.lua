return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      -- LINTING: Keeps "red squiggles" restricted to the current file for performance
      linters_by_ft = {
        dockerfile = { "trivy" },
        yaml = { "trivy" },
        terraform = { "trivy" },
        json = { "trivy" },
      },
    },
    config = function(_, opts)
      local lint = require("lint")
      lint.linters_by_ft = opts.linters_by_ft

      -- Create an Autocommand Group
      local lint_augroup = vim.api.nvim_create_augroup("lint", { clear = true })

      -- Trigger linting on Open, Save, and InsertLeave (typing finished)
      vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
        group = lint_augroup,
        callback = function()
          lint.try_lint()
        end,
      })
    end,

    -- KEYMAP: <leader>cv triggers the custom command defined below
    keys = {
      { "<leader>cv", "<cmd>Trivy<cr>", desc = "Trivy Scan (Secrets & Misconfig)" },
    },

    -- CUSTOM COMMAND: Scans the WHOLE PROJECT with specific scanners
    init = function()
      vim.api.nvim_create_user_command("Trivy", function()
        -- 1. Find the Project Root
        local root = LazyVim.root.get()

        -- 2. Construct the command
        -- We use 'trivy fs' with the specific '--scanners' flag you requested
        -- We add '; read' to keep the window open for inspection
        local cmd = "trivy fs --scanners secret,misconfig " .. root .. "; echo '\n[Press q to close]'; read"

        -- 3. Open in a large floating terminal
        Snacks.terminal(cmd, {
          win = {
            style = "float",
            title = " 󰒃 Trivy Scan: Secrets & Misconfig ",
            title_pos = "center",
            width = 0.9,
            height = 0.9,
            border = "rounded",
          },
          interactive = false,
          start_insert = false, -- Start in normal mode so you can scroll immediately
        })
      end, {})
    end,
  },
}
