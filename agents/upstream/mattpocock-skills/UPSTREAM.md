# Upstream source for Matt Pocock's skills

- Repository: https://github.com/mattpocock/skills
- Upstream commit: `1f8d61cb8488f474a657391d7d7bdb78a36642d7`
- Vendored at: 2026-12-03
- License: MIT; see [LICENSE](LICENSE), copied verbatim from the repository root.
- Upstream layout groups skills by category (`skills/<category>/<name>/`); they
  are vendored flat as `agents/skills/<name>/` because clients require the
  directory name to match the skill `name`.

## Vendored skills

| Skill | Upstream category |
| --- | --- |
| `code-review` | engineering |
| `codebase-design` | engineering |
| `grill-me` | productivity |
| `grilling` | productivity |
| `implement` | engineering |
| `improve-codebase-architecture` | engineering |
| `retro` | engineering |
| `tdd` | engineering |
| `teach` | productivity |
| `wait-what` | productivity |
| `writing-for-agents` | productivity |

Deliberately not vendored:

- `to-spec`, `to-tickets`, `wayfinder`, and `setup-matt-pocock-skills` create
  issues, labels, or per-repository config; issues here are planned by others
  and only read and implemented.
- `grill-with-docs` and `domain-modeling` write a root `GLOSSARY.md` and
  `docs/adr/`, conflicting with work repositories where `docs/` is reserved and
  specs describe only the current design.
- `pr` imposes its own PR body template; repositories here have their own
  `.github/pull_request_template.md`.
- `research`, `prototype`, and `triage` are referenced by excluded skills only.

## Local adaptations

- Removed each skill's `agents/openai.yaml` (Codex-only metadata).
- [patches/improve-codebase-architecture.patch](patches/improve-codebase-architecture.patch)
  replaces the grilling loop's `domain-modeling` step (writing `GLOSSARY.md`
  terms and offering ADRs) with "make no repository file changes during this
  loop". `sync.sh` applies every file in `patches/` and aborts without
  changing vendored skills if one no longer applies.
- [patches/code-review.patch](patches/code-review.patch) passes the Spec
  sub-agent only the spec and decisions the user stated directly, and tags each
  Standards finding _in scope_ or _follow-up_ so a review round can't grow the
  change beyond its spec.
- Skill files are otherwise verbatim. The issue tracker setting that upstream
  writes with `setup-matt-pocock-skills` is given globally in
  `agents/instructions/engineering.md` instead. `code-review` still suggests
  running that skill when no tracker is configured; the global instruction
  supplies the tracker, so it should not need to. Several skills read
  `GLOSSARY.md` or ADRs only if they exist.

## Upgrading

1. Choose a full upstream commit SHA:
   `git ls-remote https://github.com/mattpocock/skills.git HEAD`.
2. Run `make -C agents sync-mattpocock-skills SHA=<sha>` and review the diff,
   including new cross-skill references and licence changes. If a patch no
   longer applies, regenerate it against the new upstream text with
   `diff -u a/<skill>/SKILL.md b/<skill>/SKILL.md` and rerun.
3. Update the SHA and date above. To add or remove a skill, change the list in
   `sync.sh`, this file, and `MATTPOCOCK_SKILLS` in `agents/Makefile` together.
4. Validate front matter and installation as described in
   [EVALUATION.md](../../EVALUATION.md).
