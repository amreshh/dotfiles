local M = {}
local api = vim.api
local linters = { terraform = "terraform_validate", tofu = "tofu" }
local overrides = {}
local active = {}

-- A repository can contain multiple independently initialized modules.
local function module_dir(buf)
  return vim.fs.dirname(api.nvim_buf_get_name(buf))
end

function M.detect(dir)
  if overrides[dir] then
    return overrides[dir], "manual override"
  end

  for name, kind in vim.fs.dir(dir) do
    if kind ~= "directory" and (name:match("%.tofu$") or name:match("%.tofu%.json$")) then
      return "tofu", name
    end
  end

  -- Both CLIs use .terraform.lock.hcl. Only count actual provider declarations.
  local lock = vim.fs.joinpath(dir, ".terraform.lock.hcl")
  local registries = {}
  if vim.fn.filereadable(lock) == 1 then
    for _, line in ipairs(vim.fn.readfile(lock)) do
      local host = line:match('^%s*provider%s+"([^/]+)/')
      if host then
        registries[host] = true
      end
    end
  end
  local tf, tofu = registries["registry.terraform.io"], registries["registry.opentofu.org"]
  if tf and not tofu then
    return "terraform", ".terraform.lock.hcl: registry.terraform.io"
  elseif tofu and not tf then
    return "tofu", ".terraform.lock.hcl: registry.opentofu.org"
  end
  return "tofu", tf and "mixed registries (default)" or "no registry hint (default)"
end

-- Terraform and OpenTofu omit the range on missing-provider errors. Use the
-- resource type (not the instance name) only when there's one matching use.
local function provider_uses(buf)
  local ok, parser = pcall(vim.treesitter.get_parser, buf, "terraform")
  local tree = ok and parser and parser:parse()[1]
  if not tree then
    return {}
  end

  local query = vim.treesitter.query.parse(
    "terraform",
    [[
    (config_file (body (block
      (identifier) @kind . (string_lit (template_literal) @type)
      (#any-of? @kind "resource" "data"))))
  ]]
  )
  local uses = {}
  for id, node in query:iter_captures(tree:root(), buf) do
    if query.captures[id] == "type" then
      local name = vim.treesitter.get_node_text(node, buf):match("^([^_]+)")
      if name then
        uses[name] = uses[name] or {}
        table.insert(uses[name], node)
      end
    end
  end
  return uses
end

local function locate_providers(buf, diagnostics)
  local uses
  for _, diagnostic in ipairs(diagnostics) do
    local address = diagnostic.message:match("^Missing required provider %- .-requires provider ([^,%s]+)")
      or diagnostic.message:match("^(%S+): there is no package for ")
    local name = address and address:match("/([%w_-]+)$")
    -- nvim-lint only sets end_lnum when it received a source range.
    if name and diagnostic.end_lnum == nil then
      uses = uses or provider_uses(buf)
      local matches = uses[name]
      if matches and #matches == 1 then
        diagnostic.lnum, diagnostic.col, diagnostic.end_lnum, diagnostic.end_col = matches[1]:range()
      end
    end
  end
  return diagnostics
end

local function validate(buf)
  local dir = module_dir(buf)
  local runtime = M.detect(dir)
  local lint = require("lint")
  local other = runtime == "terraform" and "tofu" or "terraform"
  if active[dir] ~= runtime then
    active[dir] = runtime
    for _, sibling in ipairs(api.nvim_list_bufs()) do
      if api.nvim_buf_is_loaded(sibling) and module_dir(sibling) == dir then
        vim.diagnostic.reset(lint.get_namespace(linters[other]), sibling)
      end
    end
  end
  if vim.bo[buf].modified then
    return vim.notify("Save the buffer before validating the module", vim.log.levels.WARN)
  end
  if vim.fn.executable(runtime) == 0 then
    vim.diagnostic.reset(lint.get_namespace(linters[runtime]), buf)
    return vim.notify(runtime .. " not found in PATH; module validation skipped", vim.log.levels.WARN)
  end

  api.nvim_buf_call(buf, function()
    lint.try_lint(linters[runtime], {
      wrap_linter = function(linter)
        -- Discard results if the module switched runtimes while the CLI was running.
        local parse = linter.parser
        linter.parser = function(...)
          if active[dir] == runtime and module_dir(buf) == dir then
            return locate_providers(buf, parse(...))
          end
          return {}
        end
        return linter
      end,
    })
  end)
end

function M.attach(buf, group)
  api.nvim_clear_autocmds({ group = group, event = "BufWritePost", buffer = buf })
  api.nvim_create_autocmd("BufWritePost", {
    group = group,
    buffer = buf,
    desc = "Validate the saved Terraform or OpenTofu module",
    callback = function()
      validate(buf)
    end,
  })

  api.nvim_buf_create_user_command(buf, "IacValidate", function()
    validate(buf)
  end, { desc = "Validate the current module" })

  api.nvim_buf_create_user_command(buf, "IacInfo", function()
    local dir = module_dir(buf)
    local runtime, reason = M.detect(dir)
    vim.notify(("Module: %s\nRuntime: %s (%s)\nValidator: %s validate"):format(dir, runtime, reason, runtime))
  end, { desc = "Show the selected module validator" })

  api.nvim_buf_create_user_command(buf, "IacRuntime", function(opts)
    if opts.args ~= "auto" and not linters[opts.args] then
      return vim.notify("Use :IacRuntime terraform, tofu or auto", vim.log.levels.ERROR)
    end
    overrides[module_dir(buf)] = opts.args ~= "auto" and opts.args or nil
    validate(buf)
  end, {
    nargs = 1,
    complete = function()
      return { "auto", "terraform", "tofu" }
    end,
    desc = "Override the validator for this module in this session",
  })
end

return M
