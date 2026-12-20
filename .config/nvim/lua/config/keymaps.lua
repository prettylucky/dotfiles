-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

-- 覆盖 LazyVim 默认的窗口切换映射，改由 vim-tmux-navigator 处理，
-- 支持在 Neovim 分屏和 tmux pane 之间用 Ctrl+h/j/k/l 无缝跳转。
map("n", "<C-h>", ":<C-U>TmuxNavigateLeft<CR>", { desc = "Go to Left Window / tmux pane" })
map("n", "<C-j>", ":<C-U>TmuxNavigateDown<CR>", { desc = "Go to Lower Window / tmux pane" })
map("n", "<C-k>", ":<C-U>TmuxNavigateUp<CR>", { desc = "Go to Upper Window / tmux pane" })
map("n", "<C-l>", ":<C-U>TmuxNavigateRight<CR>", { desc = "Go to Right Window / tmux pane" })
map("n", "<C-\\>", ":<C-U>TmuxNavigatePrevious<CR>", { desc = "Go to Previous Window / tmux pane" })
