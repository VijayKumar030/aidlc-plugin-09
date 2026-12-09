#!/usr/bin/env bun
// aidlc-devin-adapter.ts — Devin lifecycle hook shim for AI-DLC engine hooks.
//
// Normalizes a Devin hook payload (stdin JSON) into the Claude Code hook
// input shape the AI-DLC engine hooks in hooks/ expect, then runs
// `bun tools/aidlc.ts engine hook <target>` as a subprocess. The
// child's stdout (decision JSON, additionalContext) and exit code pass
// through unchanged, so Devin's block/approve semantics are preserved.
//
// Usage (wired from hooks.json via scripts/aidlc-hook.sh):
//   aidlc-devin-adapter.ts <engine-hook-name>
//
// Devin supplies DEVIN_PROJECT_DIR for the project root; Claude's payload
// field is `cwd`, so it is filled in here. Devin tool names are mapped to
// the Claude Code names the engine's guards and matchers understand.

import { spawnSync } from "node:child_process";
import { existsSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const PLUGIN_ROOT = join(dirname(fileURLToPath(import.meta.url)), "..");
const ENGINE = join(PLUGIN_ROOT, "tools", "aidlc.ts");

// Devin tool_name -> Claude Code tool_name. Only mappings whose input shape
// matches are listed; anything else passes through untouched and the engine
// hooks ignore names they do not know.
const TOOL_NAMES: Record<string, string> = {
  read: "Read",
  write: "Write",
  edit: "Edit",
  apply_patch: "Edit",
  notebook_read: "NotebookRead",
  notebook_edit: "NotebookEdit",
  exec: "Bash",
  grep: "Grep",
  code_search: "Grep",
  find_file_by_name: "Glob",
  todo_write: "TaskUpdate",
  run_subagent: "Task",
  ask_user_question: "AskUserQuestion",
};

// Devin event names -> Claude Code hook_event_name values the engine knows.
const EVENT_NAMES: Record<string, string> = {
  PreToolUse: "PreToolUse",
  PostToolUse: "PostToolUse",
  PermissionRequest: "PreToolUse",
  UserPromptSubmit: "UserPromptSubmit",
  Stop: "Stop",
  PostCompaction: "PreCompact",
  SessionStart: "SessionStart",
  SessionEnd: "SessionEnd",
};

async function main(): Promise<number> {
  const target = process.argv[2];
  if (!target || !existsSync(ENGINE)) return 0;

  const raw = await Bun.stdin.text();
  let payload: Record<string, unknown> = {};
  try {
    const parsed = JSON.parse(raw || "{}");
    if (parsed && typeof parsed === "object") payload = parsed;
  } catch {
    // Unparseable payload: forward an empty object rather than fail the hook.
  }

  const toolName = typeof payload.tool_name === "string" ? payload.tool_name : "";
  const eventName =
    typeof payload.hook_event_name === "string" ? payload.hook_event_name : "";
  const cwd =
    (typeof payload.cwd === "string" && payload.cwd) ||
    process.env.DEVIN_PROJECT_DIR ||
    process.cwd();

  const normalized = {
    ...payload,
    hook_event_name: EVENT_NAMES[eventName] ?? eventName,
    tool_name: TOOL_NAMES[toolName] ?? toolName,
    cwd,
  };

  const child = spawnSync("bun", [ENGINE, "engine", "hook", target], {
    input: JSON.stringify(normalized),
    cwd,
    stdio: ["pipe", "inherit", "inherit"],
    env: { ...process.env, CLAUDE_PROJECT_DIR: cwd },
  });
  // Devin treats any non-zero exit other than 2 as a hook error. The engine
  // exits 1 when the project has no AI-DLC install — that is the normal
  // "nothing to do" case here, so clamp it to success. Exit 2 (block) and
  // stdout decision JSON still pass through untouched.
  const status = child.status ?? 0;
  return status === 2 ? 2 : 0;
}

main().then(
  (code) => process.exit(code),
  () => process.exit(0),
);
