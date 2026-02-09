return {
  -- Extend the nvim-lint plugin
  {
    "mfussenegger/nvim-lint",
    opts = function(_, opts)
      -- Initialize linters_by_ft if it doesn't exist
      opts.linters_by_ft = opts.linters_by_ft or {}

      -- Define the filetypes you want Trivy to scan
      local trivy_filetypes = { "dockerfile", "terraform", "json", "yaml" }

      for _, ft in ipairs(trivy_filetypes) do
        -- If other linters exist for this ft, append trivy. Otherwise start a new list.
        opts.linters_by_ft[ft] = opts.linters_by_ft[ft] or {}
        table.insert(opts.linters_by_ft[ft], "trivy")
      end
    end,
  },
}
