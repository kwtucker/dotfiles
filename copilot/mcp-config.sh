#!/usr/bin/env bash
# Install ~/.copilot/mcp-config.json.
#
# Without the ignored mcp-config.local.json, link the tracked file. With it,
# write a generated file whose mcpServers are the tracked servers plus the local
# ones (local wins on a name clash). A checksum of the generated file is kept so
# it is replaced or removed only while unchanged; manual edits are never lost.
#
# Usage: mcp-config.sh preflight|install|clean
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COPILOT_HOME="${COPILOT_HOME:-$HOME/.copilot}"
STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/copilot"
LINK="$HERE/../scripts/lib/link.sh"

TRACKED="$HERE/mcp-config.json"
LOCAL="$HERE/mcp-config.local.json"
DEST="$COPILOT_HOME/mcp-config.json"
STAMP="$STATE_DIR/mcp-config.sha256"

die() {
	echo "mcp-config: $*" >&2
	exit 1
}

sha256() {
	if command -v sha256sum >/dev/null 2>&1; then
		sha256sum "$1" | awk '{ print $1 }'
	else
		shasum -a 256 "$1" | awk '{ print $1 }'
	fi
}

owned_link() {
	[ -L "$DEST" ] && case "$(readlink "$DEST")" in "$HERE"/*) return 0 ;; esac
	return 1
}

# A real file this script generated and nobody has edited since.
owned_file() {
	[ -f "$DEST" ] && [ ! -L "$DEST" ] && [ -f "$STAMP" ] &&
		[ "$(sha256 "$DEST")" = "$(cat "$STAMP")" ]
}

merge() {
	command -v jq >/dev/null 2>&1 || die "jq is required to merge $LOCAL (install the copilot module's tools)"
	jq -e 'type == "object"' "$TRACKED" >/dev/null || die "$TRACKED is not a JSON object"
	jq -e 'type == "object"' "$LOCAL" >/dev/null || die "$LOCAL is not a JSON object"
	jq -s '.[0] + {mcpServers: ((.[0].mcpServers // {}) + (.[1].mcpServers // {}))}' "$TRACKED" "$LOCAL"
}

preflight() {
	if [ -f "$LOCAL" ]; then
		merge >/dev/null
		if [ -L "$DEST" ] && ! owned_link; then
			die "$DEST links outside this checkout; move it aside and re-run"
		fi
		if [ -e "$DEST" ] && [ ! -L "$DEST" ] && ! owned_file; then
			# An identical file (for example, regenerated after a lost stamp) is safe.
			if ! cmp -s "$DEST" <(merge); then
				die "$DEST was changed since it was generated; move edits into $TRACKED or $LOCAL, then remove it and re-run"
			fi
		fi
	else
		if owned_file; then
			return 0
		fi
		"$LINK" preflight_file "$TRACKED" "$DEST"
	fi
}

install() {
	preflight
	mkdir -p "$COPILOT_HOME"
	if [ -f "$LOCAL" ]; then
		tmp="$(mktemp "$COPILOT_HOME/.mcp-config.json.XXXXXX")"
		trap 'rm -f "$tmp"' EXIT
		merge >"$tmp"
		chmod 644 "$tmp"
		owned_link && rm "$DEST"
		mv "$tmp" "$DEST"
		trap - EXIT
		mkdir -p "$STATE_DIR"
		sha256 "$DEST" >"$STAMP"
		echo "generated: $DEST (tracked + local MCP servers)"
	else
		if owned_file; then
			rm "$DEST" "$STAMP"
		fi
		"$LINK" link_file "$TRACKED" "$DEST"
	fi
}

clean() {
	if owned_link; then
		rm "$DEST"
	elif owned_file; then
		rm "$DEST"
	elif [ -f "$DEST" ] && [ ! -L "$DEST" ] && [ -f "$STAMP" ]; then
		echo "mcp-config: left $DEST (changed since it was generated)" >&2
		return 0
	fi
	rm -f "$STAMP"
}

case "${1:-}" in
preflight) preflight ;;
install) install ;;
clean) clean ;;
*)
	echo "Usage: $0 preflight|install|clean" >&2
	exit 2
	;;
esac
