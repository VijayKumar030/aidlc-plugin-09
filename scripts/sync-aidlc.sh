#!/usr/bin/env bash
# Re-sync AI-DLC assets from an aidlc-workflows checkout into this plugin.
# Usage: scripts/sync-aidlc.sh [path-to-aidlc-workflows]
# Copies core/ contents to the plugin root (the upstream harness layout),
# refreshes the skills/ registration copies, and regenerates
# aidlc-common/stages/INDEX.md.
set -euo pipefail

SRC="${1:-${AIDLC_SRC:-../aidlc-workflows}}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CORE="$SRC/core"
[ -d "$CORE/agents" ] || { echo "error: $CORE/agents not found" >&2; exit 1; }

# Upstream core dirs that live at the plugin root.
for d in agents aidlc-common hooks knowledge memory scopes sensors templates tools; do
  rm -rf "$ROOT/$d"
  cp -R "$CORE/$d" "$ROOT/$d"
done
# skills/ merges: upstream skills are refreshed in place; plugin-authored
# skills (aidlc, aidlc-plugin, per-agent wrappers) are left untouched.
for d in "$CORE"/skills/*/; do
  name="$(basename "$d")"
  rm -rf "$ROOT/skills/$name"
  cp -R "$d" "$ROOT/skills/$name"
done
cp "$CORE"/markdown.d.ts "$ROOT/markdown.d.ts" 2>/dev/null || true
cp "$SRC/LICENSE" "$ROOT/LICENSE"

# Plugin-added files that are not part of upstream core.
mkdir -p "$ROOT/gates"
cp "$ROOT/scripts/gates-README.md" "$ROOT/gates/README.md"

python3 "$ROOT/scripts/build-index.py" "$ROOT"

# Compile the stage graph to generate stage-graph.json and scope-grid.json
# These files are required by the hooks and sensors system
echo "Compiling stage graph..."
cd "$ROOT"
mkdir -p .claude
cp -r tools aidlc-common agents scopes .claude/
bun .claude/tools/aidlc-graph.ts compile
cp .claude/tools/data/stage-graph.json tools/data/
cp .claude/tools/data/scope-grid.json tools/data/
rm -rf .claude
cd - > /dev/null

{
  echo "source: $(git -C "$SRC" remote get-url origin 2>/dev/null | sed -E "s#https://[^/]*/proxy/#https://#; s#//[^@/]*@#//#" || echo "$SRC")"
  if git -C "$SRC" describe --tags --exact-match >/dev/null 2>&1; then
    echo "tag: $(git -C "$SRC" describe --tags --exact-match)"
  fi
  echo "commit: $(git -C "$SRC" rev-parse HEAD 2>/dev/null || echo unknown)"
} > "$ROOT/SOURCE"
echo "synced from $SRC"
