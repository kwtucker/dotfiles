include ../env.mk

MODULE_NAME := macos

# macOS user defaults, one per line: domain|key|type|value. Use -g for the
# global domain; type is bool, int, float, or string. Values must not contain
# spaces or '|'. `clean` deletes each key, restoring the macOS default.

# Finder
MACOS_DEFAULTS := \
	com.apple.finder|AppleShowAllFiles|bool|true \
	-g|AppleShowAllFiles|bool|true \
	-g|AppleShowAllExtensions|bool|true \
	com.apple.finder|ShowPathbar|bool|true \
	com.apple.finder|ShowStatusBar|bool|true \
	com.apple.finder|_FXShowPosixPathInTitle|bool|true \
	com.apple.finder|_FXSortFoldersFirst|bool|true \
	com.apple.finder|FXEnableExtensionChangeWarning|bool|false \
	com.apple.finder|FXDefaultSearchScope|string|SCcf \
	com.apple.finder|FXPreferredViewStyle|string|Nlsv \
	com.apple.desktopservices|DSDontWriteNetworkStores|bool|true \
	com.apple.desktopservices|DSDontWriteUSBStores|bool|true

# Typing and text
MACOS_DEFAULTS += \
	-g|ApplePressAndHoldEnabled|bool|false \
	-g|NSAutomaticQuoteSubstitutionEnabled|bool|false \
	-g|NSAutomaticDashSubstitutionEnabled|bool|false \
	-g|NSAutomaticSpellingCorrectionEnabled|bool|false \
	-g|NSAutomaticCapitalizationEnabled|bool|false \
	-g|NSAutomaticPeriodSubstitutionEnabled|bool|false \
	-g|KeyRepeat|int|2 \
	-g|InitialKeyRepeat|int|15

# Save and print dialogs
MACOS_DEFAULTS += \
	-g|NSNavPanelExpandedStateForSaveMode|bool|true \
	-g|NSNavPanelExpandedStateForSaveMode2|bool|true \
	-g|PMPrintingExpandedStateForPrint|bool|true \
	-g|PMPrintingExpandedStateForPrint2|bool|true \
	-g|NSDocumentSaveNewDocumentsToCloud|bool|false

# Dock and Spaces
MACOS_DEFAULTS += \
	com.apple.dock|mru-spaces|bool|false \
	com.apple.dock|show-recents|bool|false \
	com.apple.dock|autohide|bool|true \
	com.apple.dock|autohide-delay|float|0

# Screenshots
MACOS_DEFAULTS += \
	com.apple.screencapture|disable-shadow|bool|true \
	com.apple.screencapture|location|string|$(HOME)/Desktop

# Other apps. Sandboxed apps (e.g. TextEdit) keep preferences in containers
# that need Full Disk Access to write, so they are deliberately left out.
MACOS_DEFAULTS += \
	com.apple.TimeMachine|DoNotOfferNewDisksForBackup|bool|true

MACOS_ENTRIES := $(foreach e,$(MACOS_DEFAULTS),'$(e)')

# Shell snippet: split $entry into domain, key, type, and value, and set $want
# to the form `defaults read` prints (booleans read back as 1 or 0).
MACOS_PARSE_ENTRY := \
	IFS='|'; set -- $$entry; unset IFS; \
	domain=$$1; key=$$2; type=$$3; value=$$4; want=$$value; \
	if [ "$$type" = bool ]; then \
		if [ "$$value" = true ]; then want=1; else want=0; fi; \
	fi

# Shell snippet: set $app to the process that must restart for $domain, and
# add it once to $restart.
MACOS_QUEUE_RESTART := \
	case "$$domain" in \
		com.apple.finder|com.apple.desktopservices|-g) app=Finder ;; \
		com.apple.dock) app=Dock ;; \
		com.apple.screencapture) app=SystemUIServer ;; \
		*) app= ;; \
	esac; \
	if [ -n "$$app" ]; then \
		case " $$restart " in *" $$app "*) ;; *) restart="$$restart $$app" ;; esac; \
	fi

.PHONY: install clean check

install:
	@echo "Installing $(MODULE_NAME) defaults..."
	@if [ "$(OS)" != "Darwin" ]; then \
		echo "↷ Not macOS; skipping."; \
	else \
		restart=; failed=0; \
		for entry in $(MACOS_ENTRIES); do \
			$(MACOS_PARSE_ENTRY); \
			if [ "$$(defaults read "$$domain" "$$key" 2>/dev/null)" != "$$want" ]; then \
				if defaults write "$$domain" "$$key" "-$$type" "$$value"; then \
					echo "Set $$domain $$key = $$value"; \
					$(MACOS_QUEUE_RESTART); \
				else \
					echo "⚠ Could not set $$domain $$key" >&2; failed=1; \
				fi; \
			fi; \
		done; \
		for app in $$restart; do killall "$$app" 2>/dev/null || true; done; \
		exit $$failed; \
	fi
	@echo "✅ $(MODULE_NAME) installed."

clean:
	@echo "Cleaning $(MODULE_NAME) defaults..."
	@if [ "$(OS)" != "Darwin" ]; then \
		echo "↷ Not macOS; skipping."; \
	else \
		restart=; failed=0; \
		for entry in $(MACOS_ENTRIES); do \
			$(MACOS_PARSE_ENTRY); \
			if defaults read "$$domain" "$$key" >/dev/null 2>&1; then \
				if defaults delete "$$domain" "$$key"; then \
					echo "Reset $$domain $$key to the macOS default"; \
					$(MACOS_QUEUE_RESTART); \
				else \
					echo "⚠ Could not reset $$domain $$key" >&2; failed=1; \
				fi; \
			fi; \
		done; \
		for app in $$restart; do killall "$$app" 2>/dev/null || true; done; \
		exit $$failed; \
	fi
	@echo "✅ $(MODULE_NAME) cleaned."

# Read-only drift check used by `make doctor`: prints one line per mismatch and
# exits non-zero, or a single summary line when every value matches.
check:
	@if [ "$(OS)" != "Darwin" ]; then \
		echo "skipped: not macOS"; \
	else \
		total=0; bad=0; \
		for entry in $(MACOS_ENTRIES); do \
			$(MACOS_PARSE_ENTRY); \
			total=$$((total + 1)); \
			got="$$(defaults read "$$domain" "$$key" 2>/dev/null)" || got=; \
			if [ "$$got" != "$$want" ]; then \
				echo "$$domain $$key: want $$want, got $${got:-unset}"; \
				bad=$$((bad + 1)); \
			fi; \
		done; \
		if [ "$$bad" -ne 0 ]; then exit 1; fi; \
		echo "$$total defaults match"; \
	fi
