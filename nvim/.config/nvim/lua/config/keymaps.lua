-- Search the current buffer's Git repository, even from a nested project.
vim.keymap.set("n", "<leader><space>", function()
  LazyVim.pick.open("files", { cwd = LazyVim.root.git() })
end, { desc = "Find Files (Git Root)" })

vim.keymap.set("n", "<leader>/", function()
  LazyVim.pick.open("grep", { cwd = LazyVim.root.git() })
end, { desc = "Grep (Git Root)" })
