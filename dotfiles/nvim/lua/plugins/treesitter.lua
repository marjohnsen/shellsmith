return {
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    opts = function(_, opts)
      opts.move = opts.move or {}
      opts.move.enable = true
      opts.move.set_jumps = true
      opts.move.keys = opts.move.keys or {}

      opts.move.keys.goto_next_start =
        vim.tbl_extend("force", opts.move.keys.goto_next_start or {}, { ["<leader>mj"] = "@code_cell.inner" })
      opts.move.keys.goto_previous_start =
        vim.tbl_extend("force", opts.move.keys.goto_previous_start or {}, { ["<leader>mk"] = "@code_cell.inner" })
      opts.move.keys.goto_next_end =
        vim.tbl_extend("force", opts.move.keys.goto_next_end or {}, { ["<leader>mJ"] = "@code_cell.inner" })
      opts.move.keys.goto_previous_end =
        vim.tbl_extend("force", opts.move.keys.goto_previous_end or {}, { ["<leader>mK"] = "@code_cell.inner" })
    end,
  },
}
