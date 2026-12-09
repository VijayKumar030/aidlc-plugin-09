# aidlc-plugin

AI-DLC (AI-Driven Development Life Cycle) workflow for Devin, synced from
[awslabs/aidlc-workflows](https://github.com/awslabs/aidlc-workflows) **v2.11.5**.

## Layout

```
aidlc-plugin/
├── .devin-plugin/plugin.json   # manifest (v2.11.5)
├── AGENTS.md                   # always-on workflow rules
├── hooks.json                  # Devin lifecycle hooks -> AI-DLC engine hooks
├── .mcp.json                   # AI-DLC MCP integrations (context7, AWS MCPs)
├── rules/                      # aidlc-routing.md + aidlc.md (method memory)
├── agents/                     # 14 AI-DLC agents (verbatim core/agents)
├── skills/
│   ├── aidlc/                  # conductor skill (the router)
│   ├── aidlc-plugin/           # /aidlc-plugin: full 33-stage lifecycle
│   ├── aidlc-<area>/           # per-agent slash commands (17 wrappers)
│   └── aidlc-*/                # 5 upstream AI-DLC skills (issue-report,
│                               #   knowledge, outcomes-pack, replay, session-cost)
├── aidlc-core/                 # VERBATIM upstream core/ (source of truth)
│   ├── agents/ aidlc-common/ hooks/ knowledge/ memory/ scopes/ sensors/
│   ├── skills/ templates/ tools/ LICENSE SOURCE gates/README.md INDEX
└── scripts/                    # sync-aidlc.sh, build-index.py, hook adapter
```

`aidlc-core/` is a byte-for-byte copy of upstream `core/` at tag `v2.11.5`
(see `aidlc-core/SOURCE`). `agents/` and the upstream `skills/` are
registration copies so Devin discovers them natively; `aidlc-core/` keeps the
originals.

## Commands

- `/aidlc-plugin` (or `/<plugin>:aidlc-plugin`) — full 33-stage lifecycle.
- `/aidlc <stage-slug>` — one stage via the conductor.
- `/aidlc-architecture`, `/aidlc-developer`, `/aidlc-testing`, and one
  wrapper per agent (`aidlc-architect`, `aidlc-design`, `aidlc-product`,
  `aidlc-quality`, `aidlc-devsecops`, `aidlc-aws-platform`,
  `aidlc-pipeline-deploy`, `aidlc-operations`, `aidlc-compliance`,
  `aidlc-delivery`, `aidlc-composer`, `aidlc-product-lead`,
  `aidlc-architecture-reviewer`).
- Any other SDLC request is routed by intent (`rules/aidlc-routing.md`).

## Hooks

`hooks.json` registers AI-DLC lifecycle hooks for Devin events. Commands run
`scripts/aidlc-hook.sh <engine-hook>` which invokes
`scripts/aidlc-devin-adapter.ts` (Bun) to normalize the Devin payload to the
Claude Code shape the engine hooks expect, then calls
`aidlc-core/tools/aidlc.ts engine hook <name>`. Hooks no-op when `bun` or an
AI-DLC project install is absent (Devin plugin hooks fail open).

## MCP

`.mcp.json` carries the AI-DLC optional integrations from the upstream Claude
harness: `context7` (needs `CONTEXT7_API_KEY`) and the AWS MCP servers via
`uvx`. Remove entries you do not use.

## Updating from AI-DLC

```bash
scripts/sync-aidlc.sh [path-to-aidlc-workflows-checkout]
```

Re-copies `core/` verbatim into `aidlc-core/`, refreshes the `agents/` and
`skills/` registration copies, and regenerates
`aidlc-core/aidlc-common/stages/INDEX.md`.

## License

AI-DLC content under `agents/` and `aidlc-core/` is MIT No Attribution
(`aidlc-core/LICENSE`).
