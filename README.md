# sysinit.nvim

Neovim configuration for code review and repository work.

## Nix

Import `inputs.sysinit-nvim.homeManagerModules.default` and set `programs.sysinit-neovim.enable = true`.
The module uses the pinned source. Set `programs.sysinit-neovim.configPath` to a checkout path for local development.

The module accepts extra Neovim plugins through Home Manager.

## GitHub reviews

Run `:Octo https://github.com/owner/repo/pull/123` or use the PR picker to
open a pull request. Octo uses GitHub CLI authentication.

Octo's review mappings are buffer-local. Press `,ob` to browse the changes
in a side-by-side Neovim diff without starting a review, or `,or` to start or
resume one. Use `,os` in the diff or file panel to open the submission
window. There, `,oa` approves, `,oc` submits a comment, and `,or` requests
changes.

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
