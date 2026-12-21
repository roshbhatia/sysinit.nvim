-- Rex marks the tab of a program that reports work in progress (OSC 7501).
-- Language servers do the work Neovim waits on, so the status is their
-- progress, and it goes away with the last of it. tmux does not pass the
-- sequence on.
if not vim.env.REX_BLOCK or vim.env.TMUX then
  return
end

-- The title of each progress that has begun, by client and then by token.
local running = {}
local sent = "state=clear"

local function publish(client_id, title, percentage)
  local report = "state=clear"
  if title then
    local client = vim.lsp.get_client_by_id(client_id)
    local msg = ((client and client.name .. ": " or "") .. title):gsub("%c", " "):sub(1, 200)
    report = "state=working:app=nvim:msg=" .. vim.base64.encode(msg)
    if type(percentage) == "number" then
      report = ("%s:progress=%d"):format(report, math.min(math.max(percentage, 0), 100))
    end
  end
  -- A server reports many times a second, mostly with nothing new.
  if report ~= sent then
    sent = report
    vim.api.nvim_ui_send(("\27]7501;%s\27\\"):format(report))
  end
end

-- Shows a progress that is still running, or none.
local function publish_running()
  for client_id, titles in pairs(running) do
    local _, title = next(titles)
    if title then
      return publish(client_id, title)
    end
  end
  publish()
end

local group = vim.api.nvim_create_augroup("SysinitRexStatus", { clear = true })

vim.api.nvim_create_autocmd("LspProgress", {
  group = group,
  callback = function(args)
    local client_id, params = args.data.client_id, args.data.params
    local value = params.value
    if type(value) ~= "table" then
      return
    end
    local titles = running[client_id] or {}
    running[client_id] = titles
    if value.kind == "begin" then
      titles[params.token] = value.title or ""
    elseif value.kind == "end" then
      titles[params.token] = nil
    end
    if titles[params.token] then
      publish(client_id, titles[params.token], value.percentage)
    else
      publish_running()
    end
  end,
})

-- A server that stops does not end the progress it began. The event also
-- comes for each buffer a running server leaves.
vim.api.nvim_create_autocmd("LspDetach", {
  group = group,
  callback = function(args)
    local client_id = args.data.client_id
    vim.schedule(function()
      local client = vim.lsp.get_client_by_id(client_id)
      if not client or client:is_stopped() then
        running[client_id] = nil
        publish_running()
      end
    end)
  end,
})
