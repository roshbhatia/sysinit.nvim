return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    version = "*",
    ft = { "markdown", "octo" },
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "nvim-tree/nvim-web-devicons",
    },
    opts = {
      file_types = { "markdown", "octo" },
      latex = { enabled = false },
    },
  },
}
