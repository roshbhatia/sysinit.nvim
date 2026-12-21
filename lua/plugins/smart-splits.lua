local function keep(resize)
  return function()
    resize()
    pcall(function()
      require("bufresize").register()
    end)
  end
end

-- Rex reads the terminal title to route ctrl+h/j/k/l: a key reaches Neovim
-- only while that direction still has a window, otherwise Rex moves pane
-- focus. The marker is made of zero-width characters, so the title shows the
-- file name alone: U+2063 says that Neovim is here, and one character
-- follows for each direction that has a window.
local SENTINEL = "\226\129\163"
local DIRECTIONS = { h = "\226\128\139", j = "\226\128\140", k = "\226\128\141", l = "\226\129\160" }

local function publish_title()
  local current = vim.fn.winnr()
  local marker = vim.iter({ "h", "j", "k", "l" }):filter(function(key)
    return vim.fn.winnr(key) ~= current
  end)
  vim.o.titlestring = "%t"
    .. SENTINEL
    .. marker
      :map(function(key)
        return DIRECTIONS[key]
      end)
      :join("")
end

return {
  {
    "mrjones2014/smart-splits.nvim",
    event = "VeryLazy",
    init = function()
      vim.g.smart_splits_multiplexer_integration = false
      vim.o.title = true
      vim.o.titleold = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
      publish_title()
      vim.api.nvim_create_autocmd({ "WinEnter", "WinNew", "WinResized", "VimResized", "TabEnter", "VimResume" }, {
        callback = publish_title,
      })
      vim.api.nvim_create_autocmd("WinClosed", {
        callback = function()
          vim.schedule(publish_title)
        end,
      })
      vim.api.nvim_create_autocmd("VimSuspend", {
        callback = function()
          vim.o.titlestring = vim.o.titleold:gsub("%%", "%%%%")
          vim.cmd.redraw()
        end,
      })
    end,
    config = function()
      local ft = require("utils.filetypes")
      local smart_splits = require("smart-splits")
      -- Rex moves pane focus itself at an editor edge, so a key that still
      -- arrives there must not wrap.
      local at_edge = "stop"
      local options = {
        ignored_filetypes = ft.sidebar_filetypes,
        ignored_buftypes = ft.utility_buftypes,
      }
      if smart_splits.PROTOCOL_VERSION then
        options.swap = { move_cursor = true }
        options.move = { at_edge = at_edge }
        options.resize = { amount = 3 }
      else
        options.cursor_follows_swapped_bufs = true
        options.at_edge = at_edge
        options.default_amount = 3
      end
      smart_splits.setup(options)
    end,
    keys = function()
      local smart_splits = require("smart-splits")
      return {
        {
          "<C-h>",
          function()
            smart_splits.move_cursor_left()
          end,
          mode = { "n", "i", "v", "t" },
          desc = "Move to left pane",
        },
        {
          "<C-j>",
          function()
            smart_splits.move_cursor_down()
          end,
          mode = { "n", "i", "v", "t" },
          desc = "Move to bottom pane",
        },
        {
          "<C-k>",
          function()
            smart_splits.move_cursor_up()
          end,
          mode = { "n", "i", "v", "t" },
          desc = "Move to top pane",
        },
        {
          "<C-l>",
          function()
            smart_splits.move_cursor_right()
          end,
          mode = { "n", "i", "v", "t" },
          desc = "Move to right pane",
        },
        {
          "<C-S-h>",
          keep(smart_splits.resize_left),
          mode = { "n", "i", "v", "t" },
          desc = "Decrease pane width",
        },
        {
          "<C-S-j>",
          keep(smart_splits.resize_down),
          mode = { "n", "i", "v", "t" },
          desc = "Decrease pane height",
        },
        {
          "<C-S-k>",
          keep(smart_splits.resize_up),
          mode = { "n", "i", "v", "t" },
          desc = "Increase pane height",
        },
        {
          "<C-S-l>",
          keep(smart_splits.resize_right),
          mode = { "n", "i", "v", "t" },
          desc = "Increase pane width",
        },
      }
    end,
  },
}
