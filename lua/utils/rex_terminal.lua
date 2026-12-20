local M = {}

local function rex(args)
  local result = vim.system(vim.list_extend({ "rex" }, args), { text = true }):wait(2500)
  return result.code == 0 and result.stdout or nil
end

-- The Rex block this editor runs in, when Rex can be driven from here.
function M.block()
  local block = vim.env.REX_BLOCK
  if not block or block == "" or vim.fn.executable("rex") ~= 1 then
    return nil
  end
  return block
end

-- Runs argv in a new block beside anchor and returns the new block's ID.
function M.spawn(anchor, argv, opts)
  opts = opts or {}
  local args = {
    "run",
    "--block",
    anchor,
    "--split",
    opts.direction or "right",
    "--ratio",
    tostring(opts.ratio or 50),
    "--focus=" .. tostring(opts.focus ~= false),
    "--json",
  }
  if opts.cwd then
    vim.list_extend(args, { "--cwd", opts.cwd })
  end
  if opts.label then
    vim.list_extend(args, { "--label", opts.label })
  end
  args[#args + 1] = "--"
  local output = rex(vim.list_extend(args, argv))
  local ok, created = pcall(vim.json.decode, output or "")
  return ok and type(created) == "table" and type(created.block_ids) == "table" and created.block_ids[1] or nil
end

function M.exists(block)
  local ok, listed = pcall(vim.json.decode, rex({ "block", "ls", "--json" }) or "")
  return ok
    and type(listed) == "table"
    and vim.iter(listed.blocks or {}):any(function(candidate)
      return candidate.block_id == block
    end)
end

function M.focus(block)
  return rex({ "block", "focus", block }) ~= nil
end

function M.close(block)
  return rex({ "block", "close", block }) ~= nil
end

return M
