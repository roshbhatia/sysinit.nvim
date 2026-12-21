-- The process in the foreground of a Rex block, which changes when the agent
-- there exits or is replaced.
local function foreground(block)
  local result = vim.system({ "rex", "block", "call", "--block", block, "process" }, { text = true }):wait(1500)
  local ok, process = pcall(vim.json.decode, result.code == 0 and result.stdout or "")
  local pid = ok and type(process) == "table" and type(process.foreground) == "table" and process.foreground.pid
  return type(pid) == "number" and pid or nil
end

local function open_review(range, owner)
  if vim.v.vim_did_enter == 0 then
    vim.api.nvim_create_autocmd("VimEnter", {
      once = true,
      callback = function()
        vim.schedule(function()
          open_review(range, owner)
        end)
      end,
    })
    return
  end

  -- The opener names the agent's Rex block. Review feedback goes only there,
  -- and only while the process that was running at open still is.
  local pid = type(owner) == "string" and owner:match("^block:") and foreground(owner) or nil

  require("sysinit_workbench.review").open({
    range = range,
    standalone = true,
    owner = pid and owner,
    available = function()
      return foreground(owner) == pid
    end,
  })
end

return { open = open_review }
