return {
  {
    "folke/snacks.nvim",
    opts = {
      terminal = {
        win = {
          position = "bottom",
          height = 0.25, -- 0~1 为屏幕高度比例；也可写绝对行数，如 12
        },
      },
      lazygit = {
        win = {
          style = "lazygit",
          position = "float",
          width = 0.9,
          height = 0.9,
          border = "rounded",
          title = " Lazygit ",
          title_pos = "center",
        },
      },
    },
  },
}
