-- Neovim 基础配置 + lazy.nvim 插件管理器（非 LazyVim 发行版）
-- 位置: ~/.config/nvim/init.lua
-- 修改后重新打开 nvim，或在 nvim 中执行 :source ~/.config/nvim/init.lua 即生效

-- leader 键（空格键），须在快捷键映射之前设置
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt

-- 编码与显示
opt.encoding = "utf-8"
opt.fileencoding = "utf-8"
opt.number = true                 -- 显示行号
opt.relativenumber = true         -- 相对行号（方便 gg/d2j 这类跳转）
opt.cursorline = true             -- 高亮当前行
opt.scrolloff = 8                 -- 光标距屏幕上下边缘至少 8 行
opt.signcolumn = "yes"            -- 显示标记列，避免抖动
opt.laststatus = 2                -- 总是显示状态栏
opt.showmode = true               -- 显示当前模式（-- NORMAL -- 等）
opt.termguicolors = true          -- 真彩色（终端需支持）
opt.background = "dark"

-- 缩进与制表
opt.expandtab = true              -- Tab 转为空格
opt.tabstop = 4                   -- Tab 显示宽度
opt.shiftwidth = 4                -- 自动缩进宽度
opt.softtabstop = 4
opt.autoindent = true
opt.smartindent = true

-- 搜索
opt.ignorecase = true             -- 搜索忽略大小写
opt.smartcase = true              -- 含大写字母时则区分大小写
opt.hlsearch = true               -- 高亮搜索结果
opt.incsearch = true              -- 边输边搜

-- 行为
opt.mouse = "a"                   -- 允许鼠标操作
opt.clipboard = "unnamedplus"     -- 与系统剪贴板共享（Linux 下需 xclip/wl-clipboard）
opt.splitright = true             -- 垂直分屏时新窗口在右
opt.splitbelow = true             -- 水平分屏时新窗口在下
opt.undofile = true               -- 持久化撤销历史（退出后仍可 undo）
opt.swapfile = false
opt.backup = false
opt.updatetime = 300

-- ================== 插件管理器 lazy.nvim ==================
-- 自动安装 lazy.nvim 本身（已手动 clone 时此段无操作）
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim", lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.notify("clone lazy.nvim 失败:\n" .. out, vim.log.levels.ERROR)
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
  -- 主题：Nord（改由 lazy.nvim 托管，安装在 ~/.local/share/nvim/lazy/nord.nvim）
  {
    "shaunsingh/nord.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      vim.cmd.colorscheme("nord")
    end,
  },

  -- Markdown 预览渲染（须在配色方案之后加载，故不设高 priority）
  {
    "OXY2DEV/markview.nvim",
    lazy = false,
    config = function()
      require("markview").setup({
        preview = {
          icon_provider = "internal", -- 内置图标提供者（另可选 "devicons"/"mini"，需装对应插件）
        },
      })
    end,
  },

  -- 文件树
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "MunifTanjim/nui.nvim",
      "nvim-tree/nvim-web-devicons", -- 文件图标（终端字体需支持 Nerd Font 才能正常显示）
    },
    lazy = false,
    config = function()
      require("neo-tree").setup({
        filesystem = {
          filtered_items = {
            hide_dotfiles = false, -- 显示 . 开头的文件/目录（如 .config）
          },
          hijack_netrw_behavior = "open_default", -- 用 neo-tree 打开目录，代替 netrw
        },
        window = {
          width = 30,
        },
      })
      vim.keymap.set("n", "<leader>e", ":Neotree toggle<CR>", { desc = "文件树" })
    end,
  },

  -- tmux 与 Neovim 窗口无缝切换（需同时配置 tmux 端插件）
  {
    "christoomey/vim-tmux-navigator",
    cmd = {
      "TmuxNavigateLeft",
      "TmuxNavigateDown",
      "TmuxNavigateUp",
      "TmuxNavigateRight",
      "TmuxNavigatePrevious",
      "TmuxNavigatorProcessList",
    },
    keys = {
      { "<c-h>", "<cmd><C-U>TmuxNavigateLeft<cr>" },
      { "<c-j>", "<cmd><C-U>TmuxNavigateDown<cr>" },
      { "<c-k>", "<cmd><C-U>TmuxNavigateUp<cr>" },
      { "<c-l>", "<cmd><C-U>TmuxNavigateRight<cr>" },
      { "<c-\\>", "<cmd><C-U>TmuxNavigatePrevious<cr>" },
    },
  },
})

-- ================== 快捷键 ==================
local map = vim.keymap.set

-- 保存 / 退出（<leader> 是空格键）
map("n", "<leader>w", ":w<CR>", { desc = "保存" })
map("n", "<leader>q", ":q<CR>", { desc = "退出" })

-- 清除搜索高亮
map("n", "<Esc>", ":nohlsearch<CR>", { silent = true })

-- 窗口/分屏跳转由 vim-tmux-navigator 提供（Ctrl+h/j/k/l），不再在此处覆盖映射

-- 分屏
map("n", "<leader>sv", "<C-w>v", { desc = "垂直分屏" })
map("n", "<leader>sh", "<C-w>s", { desc = "水平分屏" })
map("n", "<leader>se", "<C-w>=", { desc = "均分窗口大小" })
map("n", "<leader>sx", ":close<CR>", { desc = "关闭当前窗口" })

-- 窗口大小调整：Ctrl+方向键
map("n", "<C-Up>", ":resize +2<CR>", { silent = true })
map("n", "<C-Down>", ":resize -2<CR>", { silent = true })
map("n", "<C-Left>", ":vertical resize -2<CR>", { silent = true })
map("n", "<C-Right>", ":vertical resize +2<CR>", { silent = true })

-- 缓冲区切换
map("n", "<leader>bn", ":bnext<CR>", { desc = "下一个缓冲区" })
map("n", "<leader>bp", ":bprevious<CR>", { desc = "上一个缓冲区" })
map("n", "<leader>bd", ":bdelete<CR>", { desc = "关闭缓冲区" })

-- 移动选中的行（Visual 模式下 Alt+j/k）
map("v", "<A-j>", ":m '>+1<CR>gv=gv", { silent = true })
map("v", "<A-k>", ":m '<-2<CR>gv=gv", { silent = true })

-- Visual 模式下缩进后仍保持选中
map("v", "<", "<gv")
map("v", ">", ">gv")

-- 将选中内容粘贴而不覆盖默认寄存器（粘贴后不丢失刚复制的内容）
map("x", "<leader>p", [["_dP]], { desc = "不覆盖剪贴板粘贴" })
