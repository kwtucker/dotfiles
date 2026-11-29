return {
  {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    dependencies = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons", -- not strictly required, but recommended
      "MunifTanjim/nui.nvim",
      "s1n7ax/nvim-window-picker",
    },
    keys = {
      { "<leader>ge", false },
    },
    opts = {
      close_if_last_window = true,
      event_handlers = {
        {
          event = "file_opened",
          handler = function()
            vim.schedule(function()
              for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                if
                  vim.api.nvim_buf_is_valid(buf)
                  and vim.b[buf].dotfiles_neotree_startup_scratch
                  and vim.api.nvim_buf_get_name(buf) == ""
                  and not vim.bo[buf].modified
                  and #vim.fn.win_findbuf(buf) == 0
                then
                  vim.api.nvim_buf_delete(buf, { force = true })
                end
              end
            end)
          end,
        },
      },
      window = {
        width = 30,
      },
      filesystem = {
        filtered_items = {
          visible = true,
          show_hidden_count = true,
          hide_dotfiles = false,
          hide_gitignored = false,
          hide_by_name = {
            ".git",
            ".DS_Store",
            -- 'thumbs.db',
          },
          never_show = {},
        },
      },
    },
  },
}
