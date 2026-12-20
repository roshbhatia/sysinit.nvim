local comments = {
  add_comment = "c",
  add_reply = "R",
  delete_comment = "x",
  resolve_thread = "t",
  unresolve_thread = "T",
  next_comment = "n",
  prev_comment = "p",
}

local review_files = {
  submit_review = "s",
  discard_review = "d",
  focus_files = "f",
  toggle_files = "F",
  select_next_entry = "j",
  select_prev_entry = "k",
  select_next_unviewed_entry = "u",
  select_prev_unviewed_entry = "U",
  toggle_viewed = "v",
  review_commits = "h",
  close_review_tab = "q",
}

local keys = {
  pull_request = vim.tbl_extend("error", comments, {
    review = "r",
    list_changed_files = "f",
    list_commits = "h",
    reload = "l",
    open_in_browser = "w",
    copy_url = "y",
  }),
  review_diff = vim.tbl_extend("error", review_files, {
    add_review_comment = "c",
    add_review_suggestion = "C",
    next_thread = "n",
    prev_thread = "p",
    goto_file = "g",
  }),
  file_panel = vim.tbl_extend("error", review_files, {
    select_entry = "<CR>",
    refresh_files = "l",
  }),
  review_thread = vim.tbl_extend("error", comments, {
    add_suggestion = "C",
    select_next_entry = "j",
    select_prev_entry = "k",
    select_next_unviewed_entry = "u",
    select_prev_unviewed_entry = "U",
    close_review_tab = "q",
  }),
  submit_win = {
    approve_review = "a",
    comment_review = "c",
    request_changes = "r",
    close_review_tab = "q",
  },
}

return {
  {
    "pwntester/octo.nvim",
    cmd = "Octo",
    init = function()
      vim.treesitter.language.register("markdown", "octo")
    end,
    dependencies = {
      "nvim-lua/plenary.nvim",
      "folke/snacks.nvim",
      "nvim-tree/nvim-web-devicons",
    },
    opts = function()
      local defaults = require("octo.config").get_default_values().mappings
      local mappings = vim.tbl_map(function()
        return {}
      end, defaults)
      for kind, actions in pairs(keys) do
        for action, suffix in pairs(actions) do
          local mapping = defaults[kind][action]
          mapping.lhs = "<localleader>o" .. suffix
          mappings[kind][action] = mapping
        end
      end
      return {
        picker = "snacks",
        mappings_disable_default = true,
        mappings = mappings,
      }
    end,
    config = function(_, opts)
      require("octo").setup(opts)
      -- Octo's own diff action shows a raw patch; browse opens the side-by-side review.
      Snacks.keymap.set("n", "<localleader>ob", "<cmd>Octo review browse<cr>", { ft = "octo", desc = "Browse PR diff" })
    end,
  },
}
