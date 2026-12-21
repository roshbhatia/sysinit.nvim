-- Rex starts a program again after a restart when the program has reported
-- how (OSC 7577). auto-session restores the session of the directory when
-- Neovim starts without a file, so the report is a bare `nvim` there. The
-- token proves that the report comes from this pane. tmux does not pass the
-- sequence on, and a program started from here must not report in its place.
local token = vim.env.OSC7577_TOKEN
vim.env.OSC7577_TOKEN = nil
if not token or vim.env.TMUX or vim.fn.argc(-1) > 0 or vim.g.sysinit_pr_review then
  return
end

local function report(fields)
  -- This process is Neovim's server; Rex runs its parent, the TUI.
  local body = ("pid=%d:time=%d:%s"):format(vim.uv.os_getppid(), os.time(), fields)
  vim.api.nvim_ui_send(("\27]7577;%s:mac=%s\27\\"):format(body, vim.fn.sha256(body .. ":" .. token)))
end

local function resume()
  report(("argv=%s:cwd=%s"):format(vim.base64.encode("nvim"), vim.base64.encode(vim.fn.getcwd(-1, -1))))
end

local group = vim.api.nvim_create_augroup("SysinitRexResume", { clear = true })

vim.api.nvim_create_autocmd({ "UIEnter", "VimResume" }, { group = group, callback = resume })
-- The session belongs to the directory, so a new one is a new report.
vim.api.nvim_create_autocmd("DirChanged", { group = group, pattern = "global", callback = resume })

-- Quitting ends the record. A signal, which is what Neovim gets when Rex
-- itself ends, must leave it in place.
vim.api.nvim_create_autocmd("VimLeavePre", {
  group = group,
  callback = function()
    if vim.v.dying == 0 then
      report("clear=1")
    end
  end,
})
