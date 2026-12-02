return {
  "OXY2DEV/markview.nvim",
  lazy = false, -- plugin lazy-loads itself; recommended by the author
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons",
  },
  config = function()
    require("markview").setup({})
  end,
}
