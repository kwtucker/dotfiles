# Yazi

[Yazi](https://yazi-rs.github.io/) is installed by mise in every profile, along
with its `ya` companion CLI. `make yazi` links the config to
`$XDG_CONFIG_HOME/yazi`. It includes the Catppuccin Frappé flavor and shows
hidden and ignored files by default.

- Run `yazi` to browse in the current terminal. Outside the floating pane, Yazi uses
  its normal openers and honors `$EDITOR` for text files.
- In tmux, press **Control-Space, then `e`** to open a floating pane at the
  active pane's directory. `Enter` on a text or code file opens a separate
  Neovim in a split to the right and closes the floating pane. Press `q` to
  close the floating pane without opening a file.
- Press `z` for fzf. Choosing one file in fzf jumps to it in Yazi; press `Enter`
  there to open it. Use `s` for filename search or `S` for content search; both
  include ignored files.

The bundled flavor and syntax theme come from
[yazi-rs/flavors at `38c08d8`](https://github.com/yazi-rs/flavors/tree/38c08d8eb9ea0d28c8c911a249a08f27ba2151ac/catppuccin-frappe.yazi),
with their upstream licenses.
