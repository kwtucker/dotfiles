include ../env.mk

COPILOT_HOME ?= $(HOME)/.copilot
export COPILOT_HOME

# source:destination — source relative to this directory, destination relative to
# $(COPILOT_HOME). mcp-config.json is installed by mcp-config.sh: a link to the
# tracked file, or a merge with the ignored mcp-config.local.json when present.
LINKS := \
	settings.json:settings.json \
	instructions/engineering.instructions.md:instructions/engineering.instructions.md

.PHONY: install clean

# Link only declarative configuration, never the state/auth/session directory.
install:
	@set -e; for pair in $(LINKS); do \
		src="$(CURDIR)/$${pair%%:*}"; dest="$(COPILOT_HOME)/$${pair##*:}"; \
		$(DOTFILES_LINK) preflight_file "$$src" "$$dest"; \
	done
	@bash ./mcp-config.sh preflight
	@set -e; for pair in $(LINKS); do \
		src="$(CURDIR)/$${pair%%:*}"; dest="$(COPILOT_HOME)/$${pair##*:}"; \
		$(DOTFILES_LINK) link_file "$$src" "$$dest"; \
	done
	@bash ./mcp-config.sh install
	@echo "Copilot configuration and shared engineering instructions installed."

# Remove only links into this checkout and an unchanged generated MCP config.
clean:
	@set -e; for pair in $(LINKS); do \
		dest="$(COPILOT_HOME)/$${pair##*:}"; \
		if [ -L "$$dest" ]; then \
			case "$$(readlink "$$dest")" in \
				"$(CURDIR)"/*) rm "$$dest" ;; \
			esac; \
		fi; \
	done
	@bash ./mcp-config.sh clean
