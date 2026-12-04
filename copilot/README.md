# Copilot

Optional Copilot CLI configuration and global MCP servers. Shared engineering
instructions and skills come from [agents](../agents/README.md).

## How-to install and verify

Select this module through `LOCAL_MODULES` or provision its tools explicitly,
then run `make copilot` from the dotfiles root. The root dependency installs
shared guidance first. Authenticate interactively in Copilot; no account token
is provisioned by this module.

Use [agent discovery checks](../agents/EVALUATION.md) in a fresh CLI session.
For Desktop, inspect **Customize → Skills/MCP** and verify its actual PATH;
do not assume every CLI preference also controls Desktop.

## Reference

| Source | Destination relative to `${COPILOT_HOME:-$HOME/.copilot}` |
| --- | --- |
| `settings.json` | `settings.json` (link) |
| `mcp-config.json` + ignored `mcp-config.local.json` | `mcp-config.json` (link, or generated merge) |
| `instructions/engineering.instructions.md` | `instructions/engineering.instructions.md` (link) |

The settings select planning mode and disable automatic CLI updates and
co-author attribution. The tracked MCP file exposes `gopls mcp`; ensure gopls
is on the client's PATH through the appropriate tool profile.

[mcp-config.sh](mcp-config.sh) installs the MCP file. Without
`mcp-config.local.json` it links the tracked file. With it, it writes a
generated file whose `mcpServers` are the tracked servers plus the local ones;
a local server replaces a tracked one of the same name. A checksum under
`$XDG_STATE_HOME/dotfiles/copilot/` lets `make copilot` replace, and
`make copilot.clean` remove, the generated file only while it is unchanged.

`make copilot.clean` removes only these checkout-owned links and an unchanged
generated MCP file. It does not remove account state, sessions, personal
instructions, or the whole Copilot home.

## How-to add machine-local MCP servers

Copilot reads MCP servers only from `~/.copilot/mcp-config.json` and, walking
from the working directory to the repository root, `.mcp.json` and
`.github/mcp.json`. Only the user-level file applies in every repository,
every Git worktree, and the desktop app.

Put servers that must stay out of this public repository in ignored
`copilot/mcp-config.local.json` (same `mcpServers` format), then run
`make copilot`. Re-run it after editing either MCP source; the generated file
is not a link. Do not use `/mcp add` for lasting servers: it edits the
generated file, and the next install refuses until the change is moved into a
source file.

Never write literal tokens. Store the secret in the macOS Keychain and let the
server's command read it. Terminal-only variables such as exports in
`zsh/local` are not available to the desktop app launched from the Dock.

```sh
security add-generic-password -a "$USER" -s example-mcp -w   # prompts for the token
```

```json
{
  "mcpServers": {
    "example": {
      "type": "local",
      "command": "/bin/sh",
      "args": [
        "-c",
        "EXAMPLE_TOKEN=`security find-generic-password -s example-mcp -w` && export EXAMPLE_TOKEN && exec \"${HOME}/path/to/server\""
      ],
      "tools": ["*"]
    }
  }
}
```

Copilot expands `$VAR` and `${VAR}` in these values itself, so the command uses
backticks rather than `$(…)` and never references the token variable with `$`.
A missing Keychain entry stops the server from starting. On a new machine,
install the server, add its Keychain entry, recreate the local file, and run
`make copilot`.

Use a project's `.mcp.json` only for servers that belong to one checkout; it is
not copied into new Git worktrees when it is untracked.

## Explanation

Only declarative config is linked or generated; the mutable client state
directory remains local. Portable skill definitions are not copied into each
client module.
