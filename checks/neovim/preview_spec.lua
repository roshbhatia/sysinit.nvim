local busted = require("plenary.busted")
local assert = require("luassert")

busted.describe("preview pane lifecycle", function()
  local executable
  local executable_field
  local original_parent
  local original_preview
  local original_system
  local temporary

  busted.before_each(function()
    executable = vim.fn.executable
    executable_field = rawget(vim.fn, "executable")
    original_parent = vim.env.REX_BLOCK
    original_preview = package.loaded["utils.glow_preview"]
    original_system = vim.system
    package.loaded["utils.glow_preview"] = nil
    temporary = vim.fn.tempname() .. " preview.md"
    vim.fn.writefile({ "# Preview" }, temporary)
  end)

  busted.after_each(function()
    rawset(vim.fn, "executable", executable_field)
    vim.env.REX_BLOCK = original_parent
    vim.system = original_system
    package.loaded["utils.glow_preview"] = original_preview
    pcall(vim.api.nvim_del_augroup_by_name, "SysinitPreview")
    vim.fn.delete(temporary)
  end)

  busted.it("uses rex and an explicit block ID for terminal placement and cleanup", function()
    local calls = {}
    rawset(vim.fn, "executable", function(name)
      return (name == "glow" or name == "rex") and 1 or executable(name)
    end)
    vim.system = function(argv)
      calls[#calls + 1] = argv
      return {
        wait = function()
          return { code = 0, stdout = '{"anchor_id":"block:7","block_ids":["block:42"]}' }
        end,
      }
    end
    vim.env.REX_BLOCK = "block:7"

    local result = require("utils.glow_preview").open(temporary, { focus = false })
    assert.is_true(result.ok)
    assert.are.equal("rex", result.surface)
    assert.are.same({ "rex", "run", "--block", "block:7", "--split", "right" }, vim.list_slice(calls[1], 1, 6))
    assert.is_true(vim.tbl_contains(calls[1], "--focus=false"))
    assert.are.same({ "--", "glow", "--tui", "--", temporary }, vim.list_slice(calls[1], #calls[1] - 4))
    assert.are.equal(1, #calls)

    vim.api.nvim_exec_autocmds("VimLeavePre", { group = "SysinitPreview" })
    assert.are.same({ "rex", "block", "close", "block:42" }, calls[2])
  end)
end)
