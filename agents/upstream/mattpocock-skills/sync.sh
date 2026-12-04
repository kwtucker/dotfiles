#!/usr/bin/env bash
# Vendor selected skills from mattpocock/skills at a pinned commit, then apply
# the local patches in ./patches. Nothing is replaced unless every skill
# resolves and every patch applies.
# Usage: ./sync.sh --sha <full-commit-sha>
set -euo pipefail

REPO="mattpocock/skills"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="$(cd "$HERE/../../skills" && pwd)"

# Keep in sync with UPSTREAM.md and MATTPOCOCK_SKILLS in agents/Makefile.
SKILLS=(
	code-review
	codebase-design
	grill-me
	grilling
	implement
	improve-codebase-architecture
	retro
	tdd
	teach
	wait-what
	writing-for-agents
)

SHA=""
if [[ "${1:-}" == "--sha" && -n "${2:-}" ]]; then
	SHA="$2"
fi
if [[ ! "$SHA" =~ ^[0-9a-f]{40}$ ]]; then
	echo "Usage: $0 --sha <full 40-character commit sha>" >&2
	echo "Latest: git ls-remote https://github.com/$REPO.git HEAD" >&2
	exit 2
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Fetching $REPO@$SHA..."
curl -fsSL "https://codeload.github.com/$REPO/tar.gz/$SHA" | tar -xz -C "$TMP_DIR"
SRC="$TMP_DIR/skills-$SHA"
STAGE="$TMP_DIR/stage"
mkdir -p "$STAGE"

for name in "${SKILLS[@]}"; do
	matches=("$SRC"/skills/*/"$name"/SKILL.md)
	if [[ ${#matches[@]} -ne 1 || ! -f "${matches[0]}" ]]; then
		echo "Skill not found exactly once upstream: $name" >&2
		exit 1
	fi
	cp -R "$(dirname "${matches[0]}")" "$STAGE/$name"
	# Codex-only metadata; not used by OpenCode or Copilot.
	rm -rf "$STAGE/$name/agents"
done

for patch_file in "$HERE"/patches/*.patch; do
	[[ -e "$patch_file" ]] || continue
	if ! patch -d "$STAGE" -p1 --batch --forward --silent <"$patch_file"; then
		echo "Patch no longer applies: $patch_file" >&2
		echo "Update it against the new upstream text; vendored skills are unchanged." >&2
		exit 1
	fi
	echo "Applied $(basename "$patch_file")"
done
if find "$STAGE" -name '*.rej' -o -name '*.orig' | grep -q .; then
	echo "Patch left .rej/.orig files; vendored skills are unchanged." >&2
	exit 1
fi

for name in "${SKILLS[@]}"; do
	rm -rf "${SKILLS_DIR:?}/$name"
	cp -R "$STAGE/$name" "$SKILLS_DIR/$name"
	echo "Vendored $name"
done

cp "$SRC/LICENSE" "$HERE/LICENSE"

echo ""
echo "Done. Record $SHA and today's date in $HERE/UPSTREAM.md, then review: git diff"
