if os.getenv("DOTFILES_YAZI_PANE") then
  -- Yazi finishes tracking a detached opener as soon as it starts. A blocking
  -- opener would still be counted as unfinished when it asks Yazi to quit.
  rt.opener.edit:insert(1, {
    run = [[exec /bin/sh "${YAZI_CONFIG_HOME:-${XDG_CONFIG_HOME:-$HOME/.config}/yazi}/tmux-edit.sh" %s]],
    desc = "Open in tmux split",
    orphan = true,
    ["for"] = "unix",
  })
end
