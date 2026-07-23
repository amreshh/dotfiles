local LazyVim = require("lazyvim.util")

-- Remap <leader><space> to search files from the git root
vim.keymap.set("n", "<leader><space>", function()
  local result = vim.system({ "git", "rev-parse", "--show-toplevel" }, { text = true }):wait()

  if result.code == 0 then
    LazyVim.pick("files", { cwd = vim.trim(result.stdout) })()
  else
    LazyVim.pick("files")()
  end
end, { desc = "Find Files (Git Root)" })
