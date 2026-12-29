vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- mason.nvim loads lazily, but nvim-treesitter needs `tree-sitter` as soon as
-- a filetype attaches. Append Mason's bin so mise/system tools keep precedence.
local mason_bin = vim.fn.stdpath("data") .. "/mason/bin"
vim.env.PATH = vim.env.PATH or ""
if not vim.env.PATH:find("(^|:)" .. vim.pesc(mason_bin) .. "(:|$)") then
  vim.env.PATH = vim.env.PATH .. ":" .. mason_bin
end

-- vim.g.vscode is set dynamically by the vscode-neovim extension.
if vim.g["vscode"] then
  require("config.editing")
  require("config.lazy")
  require("config.vscode").setup()
  return
end

-- bootstrap lazy.nvim, LazyVim and your plugins
require("config.lazy")
