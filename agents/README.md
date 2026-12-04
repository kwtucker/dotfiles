# Shared agent guidance

Portable engineering instructions and skills used by OpenCode and Copilot.
This module configures discovery; it does not install a model provider or prove
that generated code is correct.

## How-to install and verify discovery

From the dotfiles root, run `make agents`, or use `make opencode` / `make copilot`
to install shared guidance before the client configuration. Provision the
client's tools separately through the selected profile.

Follow [EVALUATION.md](EVALUATION.md) to check instruction/skill discovery in a
fresh client session and evaluate representative tasks. Model calls can incur
cost; obtain permission before running evaluations.

To refresh the vendored commit skill deliberately:

```sh
make -C agents sync-skills SKILL_SYNC_ARGS="--sha REPLACE_WITH_COMMIT"
```

To refresh the skills vendored from Matt Pocock's repository, follow
[upstream/mattpocock-skills/UPSTREAM.md](upstream/mattpocock-skills/UPSTREAM.md):

```sh
make -C agents sync-mattpocock-skills SHA=REPLACE_WITH_FULL_COMMIT
```

Review upstream changes and licensing before applying them. These change
tracked skill files; they are not discovery checks.

## Reference

| Source | Installed destination |
| --- | --- |
| `instructions/engineering.md` | `~/.agents/instructions/engineering.md` |
| `skills/conventional-commits` | `~/.agents/skills/conventional-commits` |
| `skills/go-development` | `~/.agents/skills/go-development` |
| `skills/caveman` | `~/.agents/skills/caveman` |
| `skills/<name>` for each skill in `MATTPOCOCK_SKILLS` | `~/.agents/skills/<name>` |

The workflow skills from `mattpocock/skills` are listed with their pinned commit
in [UPSTREAM.md](upstream/mattpocock-skills/UPSTREAM.md). Their issue tracker
setting comes from `instructions/engineering.md` (GitHub issues read via `gh`)
rather than per-repository setup files.

`make agents.clean` removes only the exact managed links. It preserves the
parent directory and other tools' skills. Read the [Makefile](Makefile) for the
authoritative link list.

## Explanation

Shared behavior lives here once; client-specific config stays in the client
module. Detailed Go references are loaded on demand instead of expanding every
session's global context. Repository `AGENTS.md` is checkout guidance, not the
global instruction file. Existing skills and policies remain operational assets.
