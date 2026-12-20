return {
  {
    "nickjvandyke/opencode.nvim",
    -- main 分支支持当前安装的 OpenCode v2
    event = "VeryLazy",
    config = function()
      ---@type opencode.Opts
      vim.g.opencode_opts = {
        -- 默认配置即可；如需覆盖可参考：
        -- https://github.com/nickjvandyke/opencode.nvim/blob/main/lua/opencode/config.lua
      }

      local opencode = require("opencode")

      -- 发送当前选区/光标位置作为上下文提问
      vim.keymap.set({ "n", "x" }, "<leader>oa", function()
        opencode.ask("@this: ")
      end, { desc = "Ask OpenCode" })

      -- 打开 OpenCode 预设动作/提示选择器
      vim.keymap.set({ "n", "x" }, "<leader>os", function()
        opencode.select()
      end, { desc = "Select OpenCode action" })

      -- 操作符：go{motion} 发送范围，goo 发送当前行
      vim.keymap.set({ "n", "x" }, "go", function()
        return opencode.operator("@this")
      end, { desc = "Send range to OpenCode", expr = true })

      vim.keymap.set({ "n" }, "goo", function()
        return opencode.operator("@this") .. "_"
      end, { desc = "Send line to OpenCode", expr = true })
    end,
  },
}
