vim.keymap.set("n", "<C-j>", "3j", { desc = "Down 3 lines" })
vim.keymap.set("n", "<C-k>", "3k", { desc = "Up 3 lines" })
vim.keymap.set("n", "H", "^", { desc = "Go to Line start" })
vim.keymap.set("n", "L", "$", { desc = "Go to Line end" })

vim.keymap.set("v", "<C-j>", "3j", { desc = "Down 3 lines" })
vim.keymap.set("v", "<C-k>", "3k", { desc = "Up 3 lines" })
vim.keymap.set("v", "H", "^", { desc = "Go to Line start" })
vim.keymap.set("v", "L", "$", { desc = "Go to Line end" })


vim.keymap.set("i", "jj", "<Esc>", { desc = "Exit insert mode" })

vim.keymap.set("n", "<A-H>", "gT", { desc = "Previous tab" })
vim.keymap.set("n", "<A-L>", "gt", { desc = "Next tab" })

-- Replace LazyVim's Ctrl+/ terminal shortcuts.
for _, key in ipairs({ "<C-/>", "<C-_>" }) do
  vim.keymap.del({ "n", "t" }, key)
end

-- Accept Cmd+J directly or as F12 when forwarded over SSH.
local function toggle_terminal()
  local term = vim.b.snacks_terminal
  Snacks.terminal(nil, { cwd = term and term.cwd or LazyVim.root() })
end

for _, key in ipairs({ "<D-j>", "<F12>" }) do
  vim.keymap.set({ "n", "t" }, key, toggle_terminal, { desc = "Toggle Terminal" })
end
