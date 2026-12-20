local function tmux_select(dir)
  local pane = vim.env.TMUX_PANE
  if not pane or pane == "" then
    return
  end
  vim.fn.system({ "tmux", "select-pane", "-t", pane, "-" .. dir })
end

return {
  {
    "christoomey/vim-tmux-navigator",
    lazy = false,
  },
  {
    "folke/snacks.nvim",
    optional = true,
    opts = {
      picker = {
        sources = {
          explorer = {
            win = {
              list = {
                keys = {
                  -- Snacks Explorer 是浮窗形式的 picker：
                  -- 默认 <C-j>/<C-k> 被 picker 占用为上下移动列表，
                  -- <C-h> 会被 wincmd 处理成回到下面的编辑窗口。
                  -- 这里改为直接从当前 tmux pane 向对应方向切换。
                  ["<C-h>"] = { function() tmux_select("L") end, desc = "tmux pane left" },
                  ["<C-j>"] = { function() tmux_select("D") end, desc = "tmux pane down" },
                  ["<C-k>"] = { function() tmux_select("U") end, desc = "tmux pane up" },
                },
              },
            },
          },
        },
      },
    },
  },
}
