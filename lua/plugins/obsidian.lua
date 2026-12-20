local vault = vim.fs.normalize("~/orgfiles")

return {
  {
    "obsidian-nvim/obsidian.nvim",
    version = "*",
    cmd = "Obsidian",
    event = {
      "BufReadPre " .. vault .. "/**.md",
      "BufNewFile " .. vault .. "/**.md",
    },
    dependencies = {
      "folke/snacks.nvim",
    },
    config = function()
      require("obsidian").setup({
        legacy_commands = false,
        workspaces = {
          {
            name = "MainVault",
            path = vault,
          },
        },
        notes_subdir = "inbox",
        new_notes_location = "notes_subdir",
        note_id_func = require("obsidian.builtin").title_id,
        frontmatter = {
          enabled = false,
        },
        daily_notes = {
          folder = "inbox",
        },
        attachments = {
          folder = "assets",
        },
        picker = {
          name = "snacks.picker",
        },
        ui = {
          enable = false,
        },
      })

      -- markdown-oxide owns completion and references; drop obsidian-ls duplicates.
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("sysinit_obsidian_ls", { clear = true }),
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if client and client.name == "obsidian-ls" then
            client.server_capabilities.completionProvider = nil
            client.server_capabilities.referencesProvider = nil
          end
        end,
      })

      local function map(lhs, cmd, desc)
        Snacks.keymap.set("n", lhs, "<cmd>Obsidian " .. cmd .. "<cr>", { lsp = { name = "obsidian-ls" }, desc = desc })
      end
      map("<localleader>on", "new", "New note")
      map("<localleader>od", "today", "Daily note")
      map("<localleader>os", "search", "Search notes")
      map("<localleader>of", "follow_link", "Follow link")
      map("<localleader>ob", "backlinks", "Backlinks")
      map("<localleader>op", "paste_img", "Paste image")
    end,
  },
}
