#!/usr/bin/env bash
# Forward a Devin lifecycle hook event to an AI-DLC engine hook.
# Usage: aidlc-hook.sh <engine-hook-name>
# Reads the Devin hook payload on stdin; the adapter normalizes it and calls
# `bun aidlc-core/tools/aidlc.ts engine hook <name>`. No-ops (exit 0) when bun
# or the engine is unavailable so hooks never break the session.
set -u
TARGET="${1:?usage: aidlc-hook.sh <engine-hook-name>}"

ROOT="${DEVIN_PLUGIN_ROOT:-${CLAUDE_PLUGIN_ROOT:-}}"
if [ -z "$ROOT" ]; then
  ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fi
ROOT="$(cd "$ROOT" && pwd)"

command -v bun >/dev/null 2>&1 || exit 0
[ -f "$ROOT/aidlc-core/tools/aidlc.ts" ] || exit 0
[ -f "$ROOT/scripts/aidlc-devin-adapter.ts" ] || exit 0

exec bun "$ROOT/scripts/aidlc-devin-adapter.ts" "$TARGET"
