local M = {}
local index

local function git(args, env)
  return vim.system(vim.list_extend({ "git" }, args), { env = env }):wait()
end

local function prepare_index()
  local env = { GIT_INDEX_FILE = index.temporary }
  vim.uv.fs_unlink(index.temporary)
  if vim.uv.fs_stat(index.source) then
    assert(vim.uv.fs_copyfile(index.source, index.temporary))
  end
  local untracked = git({ "ls-files", "--others", "--exclude-standard", "-z" }, env)
  assert(untracked.code == 0, untracked.stderr)
  local files = vim.split(untracked.stdout, "\0", { plain = true, trimempty = true })
  if #files > 0 then
    local added = git(vim.list_extend({ "--literal-pathspecs", "add", "--intent-to-add", "--" }, files), env)
    assert(added.code == 0, added.stderr)
  end
  vim.env.GIT_INDEX_FILE = index.temporary
end

-- Reviewr leaves untracked files out of a review; a private copy of the index
-- that lists them as intended additions brings them in.
local function include_untracked(reviewr)
  local resolved = git({ "rev-parse", "--path-format=absolute", "--git-path", "index" })
  if resolved.code ~= 0 then
    return
  end
  local directory = vim.fn.tempname()
  assert(vim.fn.mkdir(directory, "", 448) == 1)
  index = { source = vim.trim(resolved.stdout), temporary = directory .. "/index" }
  vim.api.nvim_create_autocmd("VimLeavePre", {
    once = true,
    callback = function()
      vim.fn.delete(directory, "rf")
    end,
  })
  prepare_index()
  local refresh = reviewr.refresh
  reviewr.refresh = function()
    prepare_index()
    return refresh()
  end
  local mark_turn = reviewr.mark_turn
  reviewr.mark_turn = function(opts)
    prepare_index()
    return mark_turn(opts)
  end
end

-- Reviewr finds agents and follows their turns only when REX_SESSION names
-- its session, and Rex exports just REX_BLOCK to a pane.
local function name_session()
  if (vim.env.REX_SESSION or "") ~= "" or (vim.env.REX_BLOCK or "") == "" then
    return
  end
  local agent = vim.g.reviewr_agent
  local session = type(agent) == "table" and agent.session
  if not session then
    local result = vim.system({ "rex", "block", "inspect", vim.env.REX_BLOCK, "--json" }, { text = true }):wait(1500)
    local ok, block = pcall(vim.json.decode, result.code == 0 and result.stdout or "")
    session = ok and type(block) == "table" and block.session_id
  end
  if type(session) == "string" then
    vim.env.REX_SESSION = session
  end
end

-- Opens the review of `scope`, or of the uncommitted changes without one. A
-- Neovim that Reviewr's Rex module started only for the review (it sets
-- vim.g.reviewr_standalone) also reviews untracked files.
function M.open(scope)
  require("sysinit_workbench.review_layout").setup()
  local reviewr = require("reviewr")
  name_session()
  reviewr.setup({ send_mode = "queue" })
  if vim.g.reviewr_standalone and not index then
    include_untracked(reviewr)
  end
  if scope then
    return reviewr.set_scope(scope) ~= nil
  end
  return reviewr.open()
end

-- The command Reviewr's Rex module runs in the Neovim it starts. Startup
-- commands run before VimEnter, where the session restore and the dashboard
-- would cover the review, so the session is left alone and the review waits.
function M.start(scope)
  vim.g.sysinit_pr_review = true
  if vim.v.vim_did_enter == 1 then
    return M.open(scope)
  end
  vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    callback = function()
      vim.schedule(function()
        M.open(scope)
      end)
    end,
  })
end

return M
