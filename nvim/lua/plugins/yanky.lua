return {
  {
    "gbprod/yanky.nvim",
    opts = {
      system_clipboard = {
        sync_with_ring = not vim.env.SSH_CONNECTION,
        clipboard_register = "+",
      },
    },
  },
}
