local default_width = 30
local width_file = vim.fn.stdpath("state") .. "/explorer_width"

local function read_saved_width()
  local f = io.open(width_file, "r")
  if not f then
    return nil
  end
  local value = tonumber(f:read("*a"))
  f:close()
  if value then
    return value
  end
end

local function write_saved_width(width)
  vim.fn.mkdir(vim.fn.stdpath("state"), "p")
  local f = io.open(width_file, "w")
  if f then
    f:write(tostring(width))
    f:close()
  end
end

local function explorer_width_limits()
  local min_width = 20
  local max_width = math.max(min_width, vim.o.columns - 20)
  return min_width, max_width
end

local function set_saved_explorer_width(width)
  local min_width, max_width = explorer_width_limits()
  width = math.max(min_width, math.min(max_width, width))

  local ok, snacks = pcall(require, "snacks")
  if not ok then
    return
  end

  local cfg = snacks.config.picker
  local source = cfg and cfg.sources and cfg.sources.explorer
  local layout = source and source.layout and source.layout.layout
  if layout then
    layout.width = width
  end
  write_saved_width(width)
end

local function resize_explorer(picker, delta)
  local root = picker and picker.layout and picker.layout.root
  local win = root and root.win
  if not win or not vim.api.nvim_win_is_valid(win) then
    return
  end

  local width = vim.api.nvim_win_get_width(win) + delta
  local min_width, max_width = explorer_width_limits()
  width = math.max(min_width, math.min(max_width, width))

  vim.api.nvim_win_set_width(win, width)
  set_saved_explorer_width(width)
end

-- `>`/`<` 快捷键和鼠标拖动/窗口命令都通过 WinResized 持久化 Explorer 宽度
local group = vim.api.nvim_create_augroup("user_explorer_width", { clear = true })
vim.api.nvim_create_autocmd("WinResized", {
  group = group,
  callback = function()
    local ok, snacks = pcall(require, "snacks")
    if not ok or not snacks.picker then
      return
    end

    local picker = snacks.picker.get({ source = "explorer" })[1]
    local root = picker and picker.layout and picker.layout.root
    local win = root and root.win
    if not win or not vim.api.nvim_win_is_valid(win) then
      return
    end

    local changed = vim.v.event and vim.v.event.windows or {}
    if not vim.tbl_contains(changed, win) then
      return
    end

    set_saved_explorer_width(vim.api.nvim_win_get_width(win))
  end,
})

return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          explorer = {
            layout = {
              layout = {
                width = read_saved_width() or default_width,
                min_width = 20,
              },
            },
            actions = {
              explorer_wider = {
                action = function(picker)
                  resize_explorer(picker, 4)
                end,
                desc = "Explorer: wider",
              },
              explorer_narrower = {
                action = function(picker)
                  resize_explorer(picker, -4)
                end,
                desc = "Explorer: narrower",
              },
            },
            win = {
              list = {
                keys = {
                  [">"] = "explorer_wider",
                  ["<"] = "explorer_narrower",
                },
              },
            },
          },
        },
      },
    },
  },
}
