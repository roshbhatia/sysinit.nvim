# sysinit.nvim

Neovim configuration for code review and repository work.

## Nix

Import `inputs.sysinit-nvim.homeManagerModules.default` and set `programs.sysinit-neovim.enable = true`.
The module uses the pinned source. Set `programs.sysinit-neovim.configPath` to a checkout path for local development.

The module accepts extra Neovim plugins through Home Manager.

## Reviews in Diffview

`<leader>dp` opens the pull request of the current branch in Diffview, from
its merge base with the base branch to `HEAD`. GitHub CLI names the base.
`<leader>dt` opens the edits of the last agent turn that the dotfiles'
review hook recorded for the checkout, the range its printed link opens.

Use `,of` for changed files, `,oj` and `,ok` to move between files, and
`,ov` to toggle whether a file is viewed. In a diff, `,oc` adds an inline
comment and `,oC` adds a suggestion. Both also work with a visual selection.
Use `,oq` to leave the review and `,od` to discard a pending review.

Use `:DiffviewOpen` for local working-tree diffs.

## Local Git and agent activity

Press `Space g g` for Neogit and `Space d d` for Diffview. In an existing
editor, run `:Changes` for change groups, `:Traces` for local sessions, or
`:Traces --all` to search across checkouts. Both commands accept flags from
their corresponding CLI. Run `:Traces ID` to open an exact transcript.

## Checks

Run `nix flake check` to execute the headless editor suite.
