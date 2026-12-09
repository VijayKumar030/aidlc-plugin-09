#!/usr/bin/env bash
# Re-sync AI-DLC assets from an aidlc-workflows checkout into this plugin.
# Usage: scripts/sync-aidlc.sh [path-to-aidlc-workflows]
# Copies core/ verbatim into aidlc-core/, refreshes the agents/ and skills/
# registration copies, and regenerates aidlc-core/aidlc-common/stages/INDEX.md.
set -euo pipefail

SRC="${1:-${AIDLC_SRC:-../aidlc-workflows}}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CORE="$SRC/core"
[ -d "$CORE/agents" ] || { echo "error: $CORE/agents not found" >&2; exit 1; }

DST="$ROOT/aidlc-core"
rm -rf "$ROOT/agents" "$DST"
mkdir -p "$ROOT/agents" "$DST"

# Verbatim copy of upstream core/ (source of truth).
cp -R "$CORE"/. "$DST/"
cp "$SRC/LICENSE" "$DST/LICENSE"

# Devin registration layer: agents and upstream skills copied unchanged.
cp "$CORE"/agents/*.md "$ROOT/agents/"
for d in "$CORE"/skills/*/; do
  cp -R "$d" "$ROOT/skills/"
done

# Plugin-added files that are not part of upstream core.
mkdir -p "$DST/gates"
cp "$ROOT/scripts/gates-README.md" "$DST/gates/README.md"

python3 "$ROOT/scripts/build-index.py" "$ROOT"

{
  echo "source: $(git -C "$SRC" remote get-url origin 2>/dev/null | sed -E "s#https://[^/]*/proxy/#https://#; s#//[^@/]*@#//#" || echo "$SRC")"
  if git -C "$SRC" describe --tags --exact-match >/dev/null 2>&1; then
    echo "tag: $(git -C "$SRC" describe --tags --exact-match)"
  fi
  echo "commit: $(git -C "$SRC" rev-parse HEAD 2>/dev/null || echo unknown)"
} > "$DST/SOURCE"
echo "synced from $SRC"
