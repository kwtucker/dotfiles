-- Keep only intentional differences from LazyVim's defaults.
vim.g.lazyvim_picker = "fzf"
vim.g.lazyvim_explorer = "neo-tree"
vim.g.lazyvim_prettier_needs_config = true
vim.g.lazyvim_lua_lsp = "emmylua_ls"

local function safe_paste(cmd)
  return function()
    local ok, lines = pcall(vim.fn.systemlist, cmd)
    if not ok or vim.v.shell_error ~= 0 then
      return { "" }
    end
    return lines
  end
end

---@class DotfilesClipboard
---@field name string
---@field copy table<string, string[]>
---@field paste table<string, fun(): string[]>
---@field cache_enabled? boolean
---@type DotfilesClipboard?
local clipboard

if vim.env.WAYLAND_DISPLAY and vim.fn.executable("wl-copy") == 1 and vim.fn.executable("wl-paste") == 1 then
  clipboard = {
    name = "wl-clipboard (empty-safe)",
    copy = {
      ["+"] = { "wl-copy", "--type", "text/plain" },
      ["*"] = { "wl-copy", "--primary", "--type", "text/plain" },
    },
    paste = {
      ["+"] = safe_paste({ "wl-paste", "--no-newline" }),
      ["*"] = safe_paste({ "wl-paste", "--no-newline", "--primary" }),
    },
  }
elseif vim.fn.has("mac") == 1 and vim.fn.executable("pbcopy") == 1 and vim.fn.executable("pbpaste") == 1 then
  clipboard = {
    name = "pbcopy (empty-safe)",
    copy = {
      ["+"] = { "pbcopy" },
      ["*"] = { "pbcopy" },
    },
    paste = {
      ["+"] = safe_paste({ "pbpaste" }),
      ["*"] = safe_paste({ "pbpaste" }),
    },
  }
elseif vim.env.DISPLAY and vim.fn.executable("xclip") == 1 then
  clipboard = {
    name = "xclip (empty-safe)",
    copy = {
      ["+"] = { "xclip", "-quiet", "-i", "-selection", "clipboard" },
      ["*"] = { "xclip", "-quiet", "-i", "-selection", "primary" },
    },
    paste = {
      ["+"] = safe_paste({ "xclip", "-o", "-selection", "clipboard" }),
      ["*"] = safe_paste({ "xclip", "-o", "-selection", "primary" }),
    },
  }
elseif vim.env.DISPLAY and vim.fn.executable("xsel") == 1 then
  clipboard = {
    name = "xsel (empty-safe)",
    copy = {
      ["+"] = { "xsel", "--nodetach", "-i", "-b" },
      ["*"] = { "xsel", "--nodetach", "-i", "-p" },
    },
    paste = {
      ["+"] = safe_paste({ "xsel", "-o", "-b" }),
      ["*"] = safe_paste({ "xsel", "-o", "-p" }),
    },
  }
end

if clipboard then
  clipboard.cache_enabled = false
  vim.g.clipboard = clipboard
end

require("config.editing")
