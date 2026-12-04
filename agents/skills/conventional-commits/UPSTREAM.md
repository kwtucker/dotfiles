# Upstream source for conventional-commits skill

- Repository: https://github.com/dantuck/claude-kit
- Upstream path: `skills/conventional-commits/`
- Vendored files:
  - `SKILL.md` ← upstream `SKILL.md` (adapted: `name: commit` → `name: conventional-commits`, dropped Claude-only `user-invocable: true`, appended Reference section)
  - `references/specification.md` ← upstream `references/specification.md` (verbatim)
- Vendored at: 2026-12-04
- Upstream commit SHA at vendor time: `f33934c2940cee9e76ddd622e65fed324e4bf30e` (HEAD of main)

## Upgrading

Run from this dotfiles repo:

```bash
make -C agents sync-skills
```

Or directly:

```bash
bash ./agents/skills/conventional-commits/sync.sh
```

The script re-downloads both raw files from `main`, re-applies the portable
adaptations to `SKILL.md`, and reminds you to record the upstream SHA above.
Review the diff with `git diff` before committing.
