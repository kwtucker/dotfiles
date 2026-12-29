local group = vim.api.nvim_create_augroup("dotfiles_filetypes", { clear = true })

-- Preserve hand-edited YAML and Markdown rather than reformatting on save.
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "yaml", "markdown" },
  callback = function(event)
    vim.b[event.buf].autoformat = false
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "markdown" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.list = false
  end,
})

local startup_group = vim.api.nvim_create_augroup("dotfiles_neotree_startup", { clear = true })

vim.api.nvim_create_autocmd("VimEnter", {
  group = startup_group,
  once = true,
  callback = function()
    local path = vim.fn.argv()[1] or ""
    local stats = path ~= "" and vim.uv.fs_stat(path)
    if not stats or stats.type ~= "directory" then
      return
    end

    vim.defer_fn(function()
      for _, win in ipairs(vim.api.nvim_list_wins()) do
        local buf = vim.api.nvim_win_get_buf(win)
        if
          vim.bo[buf].filetype ~= "neo-tree"
          and vim.api.nvim_buf_get_name(buf) == ""
          and vim.bo[buf].buftype == ""
          and not vim.bo[buf].modified
        then
          vim.b[buf].dotfiles_neotree_startup_scratch = true
          break
        end
      end
    end, 50)
  end,
})
