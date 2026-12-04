#!/bin/sh
set -eu

# The server can predate the installation and have an older mise PATH.
export PATH="$PATH:${XDG_DATA_HOME:-$HOME/.local/share}/mise/shims"

fzf_env="${XDG_CONFIG_HOME:-$HOME/.config}/fzf/env.zsh"
if [ -z "${FZF_DEFAULT_COMMAND:-}" ] && [ -r "$fzf_env" ]; then
	# shellcheck source=/dev/null
	. "$fzf_env"
fi

exec yazi
