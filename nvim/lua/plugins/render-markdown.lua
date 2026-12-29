return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        marksman = {},
      },
    },
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    opts = {
      anti_conceal = {
        enabled = true,
      },
      code = {
        sign = false,
        width = "block",
        right_pad = 1,
      },
      heading = {
        sign = false,
        icons = {},
      },
      checkbox = {
        enabled = false,
      },
    },
    ft = { "markdown", "norg", "rmd", "org", "codecompanion", "codecompanion_chat_input" },
    config = function(_, opts)
      local render_markdown = require("render-markdown") --[[@as { setup: fun(opts?: table) }]]
      render_markdown.setup(opts)
      local api = require("render-markdown.api")
      local state = require("render-markdown.state")
      local Snacks = require("snacks")
      Snacks.toggle({
        name = "Render Markdown",
        get = function()
          return state.enabled
        end,
        set = function(enabled)
          if enabled then
            api.enable()
          else
            api.disable()
          end
        end,
      }):map("<leader>um")
    end,
  },
}
