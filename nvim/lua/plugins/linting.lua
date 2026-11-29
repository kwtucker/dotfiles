return {
  {
    "mfussenegger/nvim-lint",
    opts = {
      linters = {
        actionlint = {
          condition = function(ctx)
            return vim.fs.normalize(ctx.filename):find("/.github/workflows/", 1, true) ~= nil
          end,
        },
      },
      linters_by_ft = {
        yaml = { "actionlint" },
        make = { "mbake" },
      },
    },
  },
}
