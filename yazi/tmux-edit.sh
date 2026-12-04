#!/bin/sh
set -eu

report_error() {
	# A detached opener has no terminal; send errors to the launching client.
	tmux display-message -c "$DOTFILES_YAZI_CLIENT" -d 5000 -l "$1"
}

if ! editor=$(command -v nvim); then
	report_error 'Yazi could not open a split: Neovim is not on PATH'
	exit 1
fi

# tmux recognizes a trailing semicolon in an argument as a command separator.
for path; do
	case "$path" in
	*';') path="${path%;}\;" ;;
	esac
	shift
	set -- "$@" "$path"
done

if ! error=$(tmux split-window -h -t "$DOTFILES_YAZI_PANE" -c '#{pane_current_path}' -- "$editor" -- "$@" 2>&1); then
	report_error "Yazi could not open a split: $error"
	exit 1
fi

if ! error=$(ya emit quit 2>&1); then
	report_error "File opened, but Yazi could not close: $error"
	exit 1
fi
