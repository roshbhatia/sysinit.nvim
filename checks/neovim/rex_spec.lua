local busted = require("plenary.busted")
local assert = require("luassert")

busted.describe("Rex program reports", function()
  local plugin = vim.env.SYSINIT_NVIM_CONFIG .. "/after/plugin/"
  local token = "dummy-token-replace-me"
  local sent, old_env

  busted.before_each(function()
    sent = {}
    old_env = { vim.env.OSC7577_TOKEN, vim.env.TMUX }
    vim.env.TMUX = nil
    rawset(vim.api, "nvim_ui_send", function(data)
      sent[#sent + 1] = data
    end)
  end)

  busted.after_each(function()
    vim.env.OSC7577_TOKEN, vim.env.TMUX = old_env[1], old_env[2]
    rawset(vim.api, "nvim_ui_send", nil)
    pcall(vim.api.nvim_del_augroup_by_name, "SysinitRexResume")
  end)

  local function resume_body(report)
    local body, mac = report:match("^\27%]7577;(.*):mac=(%x+)\27\\$")
    assert.are.equal(vim.fn.sha256(body .. ":" .. token), mac)
    return body:gsub("^pid=%d+:time=%d+:", "")
  end

  busted.it("reports a bare nvim in the working directory and clears it on quit", function()
    vim.env.OSC7577_TOKEN = token
    dofile(plugin .. "rex-resume.lua")
    assert.is_nil(vim.env.OSC7577_TOKEN)

    vim.api.nvim_exec_autocmds("UIEnter", { group = "SysinitRexResume" })
    vim.api.nvim_exec_autocmds("VimLeavePre", { group = "SysinitRexResume" })

    assert.are.equal("argv=bnZpbQ==:cwd=" .. vim.base64.encode(vim.fn.getcwd(-1, -1)), resume_body(sent[1]))
    assert.are.equal("clear=1", resume_body(sent[2]))
  end)

  busted.it("does not report a resume command without the pane's token", function()
    vim.env.OSC7577_TOKEN = nil
    dofile(plugin .. "rex-resume.lua")
    assert.is_false(pcall(vim.api.nvim_get_autocmds, { group = "SysinitRexResume" }))
  end)
end)
