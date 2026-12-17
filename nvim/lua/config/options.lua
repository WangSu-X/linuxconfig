-- Add the active Python virtual environment to PATH when one is selected.
local venv_path = vim.env.VIRTUAL_ENV and (vim.env.VIRTUAL_ENV .. "/bin")
if venv_path and vim.fn.isdirectory(venv_path) == 1 then
  vim.env.PATH = venv_path .. ":" .. vim.env.PATH
end

-- Keep the status line on the last row when the command line is idle.
vim.opt.cmdheight = 0

vim.opt.number = true
vim.opt.relativenumber = false

-- Share the Mac clipboard through Ghostty when editing over SSH.
if vim.env.SSH_CONNECTION then
  vim.g.clipboard = "osc52"
  vim.opt.clipboard = "unnamedplus"
end

-- Use one literal tab per indentation level, displayed as four columns.
vim.opt.expandtab = false
vim.opt.tabstop = 4
vim.opt.shiftwidth = 0
vim.opt.softtabstop = 0
