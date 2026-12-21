local M = {}

function M.open()
  require("sysinit_workbench.review_layout").setup()
  local reviewr = require("reviewr")
  reviewr.setup({ send_mode = "queue", baseline_trigger = "manual" })
  return reviewr.open()
end

return M
