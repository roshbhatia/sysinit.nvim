local function git(...)
  local result = vim.system({ "git", ... }, { text = true }):wait()
  return result.code == 0 and vim.trim(result.stdout) or nil
end

-- The pull request of the current branch, as GitHub shows it: every change
-- since the branch left its base.
local function diff_pull_request()
  vim.system(
    { "gh", "pr", "view", "--json", "baseRefName", "--jq", ".baseRefName" },
    { text = true },
    vim.schedule_wrap(function(result)
      local base = result.code == 0 and vim.trim(result.stdout) or ""
      if base == "" then
        vim.notify("This branch has no pull request.", vim.log.levels.WARN)
      elseif not git("rev-parse", "--verify", "--quiet", "origin/" .. base) then
        vim.notify("Fetch origin/" .. base .. " to compare with it.", vim.log.levels.WARN)
      else
        vim.cmd.DiffviewOpen("origin/" .. base .. "...HEAD")
      end
    end)
  )
end

-- The last agent turn in this checkout. The review hook of the dotfiles
-- keeps the trees before and after each turn under these refs and names the
-- last turn in its state directory; the link it prints opens the same range.
local function diff_last_turn()
  local root = git("rev-parse", "--show-toplevel")
  local state = vim.env.XDG_STATE_HOME or (vim.env.HOME .. "/.local/state")
  local record = root
    and vim.fs.joinpath(
      state,
      "agent-diff/links/retention",
      vim.fn.sha256(vim.uv.fs_realpath(root) or root),
      "last-completed"
    )
  local file = record and io.open(record)
  local turn = file and vim.trim(file:read("*a"))
  if file then
    file:close()
  end
  local ref = turn and turn:match("^%x+$") and ("refs/worktree/sysinit/turn-reviews/" .. turn)
  if not ref or not git("rev-parse", "--verify", "--quiet", ref .. "/after") then
    vim.notify("No agent turn is recorded for this checkout.", vim.log.levels.WARN)
    return
  end
  vim.cmd.DiffviewOpen(ref .. "/before.." .. ref .. "/after")
end

return {
  {
    "sindrets/diffview.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
    },
    cmd = {
      "DiffviewOpen",
      "DiffviewClose",
      "DiffviewToggleFiles",
      "DiffviewFileHistory",
      "DiffviewRefresh",
    },
    opts = {
      -- The file list sits under the diff, so both sides keep the full width.
      file_panel = {
        win_config = { position = "bottom", height = 12 },
      },
    },
    keys = {
      {
        "<leader>dd",
        "<cmd>DiffviewOpen<cr>",
        desc = "Open diff",
        mode = "n",
      },
      {
        "<leader>dh",
        "<cmd>DiffviewFileHistory %<cr>",
        desc = "File history",
        mode = "n",
      },
      {
        "<leader>dH",
        "<cmd>DiffviewFileHistory<cr>",
        desc = "Project history",
        mode = "n",
      },
      {
        "<leader>dp",
        diff_pull_request,
        desc = "Diff pull request",
        mode = "n",
      },
      {
        "<leader>dt",
        diff_last_turn,
        desc = "Diff last agent turn",
        mode = "n",
      },
    },
  },
}
