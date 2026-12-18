# macOS

User defaults for Finder, typing, dialogs, the Dock, and screenshots. The
module writes preferences with `defaults`; it does not link any files. It is
part of the `workstation` and `full` profiles on macOS only and is a no-op
elsewhere.

## How-to apply or verify settings

From the dotfiles root, run `make macos`. Only values that differ are written.
Afterwards Finder, the Dock, or `SystemUIServer` restart once if a setting they
read changed. A value that cannot be written prints a warning; the remaining
settings still apply and the target exits non-zero.

Verify a setting with `defaults read`; booleans print `1` or `0`:

```sh
defaults read com.apple.finder AppleShowAllFiles
defaults read -g AppleShowAllFiles
```

`make -C macos check` compares every managed value without writing anything;
`make doctor` reports the same result as `artifacts.macos`.

To add a setting, append a `domain|key|type|value` line to `MACOS_DEFAULTS` in
[Makefile](Makefile). Types are `bool`, `int`, `float`, and `string`; values
must not contain spaces or `|`.

## Reference

macOS stores preferences per app in a *domain*. Each table below covers one
domain; the heading gives the name to pass to `defaults read` or to use in
`MACOS_DEFAULTS`. Boolean values read back as `1` (true) or `0` (false).

### Finder — `com.apple.finder`

| Effect | Key | Value |
| --- | --- | --- |
| Show hidden files | `AppleShowAllFiles` | `true` |
| Show the path bar | `ShowPathbar` | `true` |
| Show the status bar | `ShowStatusBar` | `true` |
| Full path in the window title | `_FXShowPosixPathInTitle` | `true` |
| Folders sort before files | `_FXSortFoldersFirst` | `true` |
| No warning when changing an extension | `FXEnableExtensionChangeWarning` | `false` |
| Search the current folder | `FXDefaultSearchScope` | `SCcf` |
| List view by default | `FXPreferredViewStyle` | `Nlsv` |

```sh
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true
defaults write com.apple.finder _FXShowPosixPathInTitle -bool true
defaults write com.apple.finder _FXSortFoldersFirst -bool true
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder FXDefaultSearchScope -string SCcf
defaults write com.apple.finder FXPreferredViewStyle -string Nlsv
killall Finder
```

### All apps — `-g` (global domain)

`-g` is shorthand for `NSGlobalDomain`, which every app reads.

| Effect | Key | Value |
| --- | --- | --- |
| Open/Save dialogs show hidden files | `AppleShowAllFiles` | `true` |
| Always show filename extensions | `AppleShowAllExtensions` | `true` |
| Held keys repeat instead of showing accents | `ApplePressAndHoldEnabled` | `false` |
| No smart quotes | `NSAutomaticQuoteSubstitutionEnabled` | `false` |
| No smart dashes | `NSAutomaticDashSubstitutionEnabled` | `false` |
| No autocorrect | `NSAutomaticSpellingCorrectionEnabled` | `false` |
| No auto-capitalisation | `NSAutomaticCapitalizationEnabled` | `false` |
| Double space does not insert a period | `NSAutomaticPeriodSubstitutionEnabled` | `false` |
| Key repeat rate (lower is faster) | `KeyRepeat` | `2` |
| Delay before key repeat starts | `InitialKeyRepeat` | `15` |
| Expanded Save dialog | `NSNavPanelExpandedStateForSaveMode` | `true` |
| Expanded Save dialog (newer apps) | `NSNavPanelExpandedStateForSaveMode2` | `true` |
| Expanded Print dialog | `PMPrintingExpandedStateForPrint` | `true` |
| Expanded Print dialog (newer apps) | `PMPrintingExpandedStateForPrint2` | `true` |
| New documents save to disk, not iCloud | `NSDocumentSaveNewDocumentsToCloud` | `false` |

```sh
defaults write -g AppleShowAllFiles -bool true
defaults write -g AppleShowAllExtensions -bool true
defaults write -g ApplePressAndHoldEnabled -bool false
defaults write -g NSAutomaticQuoteSubstitutionEnabled -bool false
defaults write -g NSAutomaticDashSubstitutionEnabled -bool false
defaults write -g NSAutomaticSpellingCorrectionEnabled -bool false
defaults write -g NSAutomaticCapitalizationEnabled -bool false
defaults write -g NSAutomaticPeriodSubstitutionEnabled -bool false
defaults write -g KeyRepeat -int 2
defaults write -g InitialKeyRepeat -int 15
defaults write -g NSNavPanelExpandedStateForSaveMode -bool true
defaults write -g NSNavPanelExpandedStateForSaveMode2 -bool true
defaults write -g PMPrintingExpandedStateForPrint -bool true
defaults write -g PMPrintingExpandedStateForPrint2 -bool true
defaults write -g NSDocumentSaveNewDocumentsToCloud -bool false
killall Finder  # other apps pick these up when relaunched
```

### `.DS_Store` files — `com.apple.desktopservices`

| Effect | Key | Value |
| --- | --- | --- |
| None on network volumes | `DSDontWriteNetworkStores` | `true` |
| None on USB volumes | `DSDontWriteUSBStores` | `true` |

```sh
defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true
killall Finder
```

### Dock and Spaces — `com.apple.dock`

| Effect | Key | Value |
| --- | --- | --- |
| Spaces stay in the order you set | `mru-spaces` | `false` |
| No recent apps in the Dock | `show-recents` | `false` |
| Dock hides automatically | `autohide` | `true` |
| Dock reappears without delay | `autohide-delay` | `0` |

```sh
defaults write com.apple.dock mru-spaces -bool false
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
killall Dock
```

### Screenshots — `com.apple.screencapture`

| Effect | Key | Value |
| --- | --- | --- |
| No window shadow | `disable-shadow` | `true` |
| Save to the Desktop | `location` | `$HOME/Desktop` |

```sh
defaults write com.apple.screencapture disable-shadow -bool true
defaults write com.apple.screencapture location -string "$HOME/Desktop"
killall SystemUIServer
```

### Time Machine — `com.apple.TimeMachine`

| Effect | Key | Value |
| --- | --- | --- |
| No backup prompt for new disks | `DoNotOfferNewDisksForBackup` | `true` |

```sh
defaults write com.apple.TimeMachine DoNotOfferNewDisksForBackup -bool true
```

`make macos.clean` deletes these keys, restoring the macOS defaults, and
restarts the affected processes. Other preferences are untouched.

`make macos.clean` deletes these keys, restoring the macOS defaults, and
restarts the affected processes. Other preferences are untouched.

## Explanation

Apps read global (`-g`) defaults at launch, so relaunch an app to see typing
and dialog changes. Key repeat rates and `DSDontWriteNetworkStores` may need a
logout to apply fully; existing `.DS_Store` files are not removed.
`FXPreferredViewStyle` only affects folders without a saved view.

Settings that need `sudo`, weaken Gatekeeper or quarantine, depend on specific
hardware, or live in sandboxed app containers (for example TextEdit, which
needs Full Disk Access) are intentionally excluded. A managed Mac can override
any of these through MDM. Press ⌘⇧. in Finder or a file dialog to toggle hidden
files temporarily.
