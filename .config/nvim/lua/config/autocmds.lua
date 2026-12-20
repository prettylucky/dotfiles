-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (the group is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- LazyVim 默认在 markdown/text 等文件类型中开启英文拼写检查（spell），
-- 中文文本会被当作拼写错误显示为红色下划线/红字。
-- 这里保留自动换行，但关闭这些文件类型的拼写检查。
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "text", "plaintex", "typst", "gitcommit" },
  callback = function()
    vim.opt_local.spell = false
  end,
})

-- 用 `nvim /path/to/dir` 打开目录时，Neovim 默认只把目录当作参数，
-- 当前工作目录仍停留在启动它的父目录，导致 opencode.nvim 等按 cwd
-- 查找项目 session 的插件找不到对应项目。这里在启动时自动 cd 进目录。
vim.api.nvim_create_autocmd("VimEnter", {
  desc = "cd into the directory when Neovim is launched with a directory argument",
  callback = function()
    local arg = vim.fn.argv(0)
    if arg ~= "" and vim.fn.isdirectory(arg) == 1 then
      vim.fn.chdir(vim.fn.fnamemodify(arg, ":p"))
    end
  end,
})
