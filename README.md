# aidlc-plugin

AI-DLC (AI-Driven Development Life Cycle) workflow for Devin, synced from
[awslabs/aidlc-workflows](https://github.com/awslabs/aidlc-workflows) **v2.11.5**
(tag `v2.11.5`, commit `30d674ed196c7051222130ce344bf513c82eff2b`).

## Layout — upstream harness layout at the plugin root

Upstream `core/` is copied **verbatim** to the plugin root, keeping its
original harness layout — `{{HARNESS_DIR}}` resolves to the plugin root
itself:

```
aidlc-plugin/
├── .devin-plugin/plugin.json   # manifest (v2.11.5)
├── AGENTS.md                   # always-on workflow rules
├── hooks.json                  # Devin lifecycle hooks -> AI-DLC engine hooks
├── .mcp.json                   # AI-DLC MCP integrations (context7, AWS MCPs)
├── rules/                      # aidlc-routing.md + aidlc.md — DEVIN LAYER
├── skills/                     # DEVIN LAYER: conductor + per-agent commands
│   ├── aidlc/                  #   conductor skill (the router)
│   ├── aidlc-plugin/           #   /aidlc-plugin: full 33-stage lifecycle
│   ├── aidlc-<area>/           #   per-agent slash commands (16 + 2 aliases)
│   └── aidlc-issue-report, aidlc-knowledge, aidlc-outcomes-pack,
│       aidlc-replay, aidlc-session-cost   # verbatim upstream skills
├── agents/                     # 14 AI-DLC agents — verbatim upstream
├── aidlc-common/               # conductor.md, protocols/, stages/ (+INDEX.md)
├── hooks/                      # engine hook modules (aidlc-*.ts)
├── knowledge/                  # per-agent + aidlc-shared knowledge
├── memory/                     # org/team/project memory templates
├── scopes/                     # 11 scope definitions
├── sensors/                    # 6 sensor definitions
├── templates/                  # onboarding templates
├── tools/                      # engine sources (aidlc.ts entry point)
├── gates/README.md             # plugin-added gate index
├── LICENSE  SOURCE             # upstream license + sync provenance
└── scripts/                    # sync-aidlc.sh, build-index.py, hook adapter
```

**Source of truth vs registration layer.** The upstream directories
(`agents/`, `aidlc-common/`, `hooks/`, `knowledge/`, `memory/`, `scopes/`,
`sensors/`, `templates/`, `tools/`) are verbatim copies of `core/` @ v2.11.5 —
never edited by hand; `scripts/sync-aidlc.sh` refreshes them. `skills/` and
`rules/` are the Devin registration layer: the conductor and per-agent
slash-command wrappers are plugin-authored routers, and the five upstream
skills sit alongside them unchanged.

## Agent execution contract — no hidden substitution

Direct agent commands (`/aidlc-<agent>`) and stage routing execute the **exact**
AI-DLC agent selected:

- Each slash-command skill reads `<plugin>/agents/<agent>.md` **in full** and
  adopts that persona; the file is never paraphrased into a different brief.
- The stage's `lead_agent` in `aidlc-common/stages/INDEX.md` is authoritative.
  `support_agents` and `reviewer` join only as the stage file directs — never
  as replacements for the lead.
- There is no orchestration layer that substitutes one agent for another, no
  delegation to a different workflow, and no rerouting: intent maps to an
  agent, the agent maps to its stages, stages run in `requires_stage` order.
- Where the host supports subagents, `mode: subagent` stages dispatch the
  agent profile itself; otherwise the same agent file is worked inline.

## Commands

Plugin skills are namespaced `/<plugin>:<skill>`; the names below are the
skill names. Every AI-DLC agent has a direct command:

| Command | Agent |
| --- | --- |
| `/aidlc-plugin` | Full 33-stage lifecycle (all phases, scope-filtered) |
| `/aidlc` | Conductor: full workflow, one stage, or one agent |
| `/aidlc-architect`, `/aidlc-architecture` | `aidlc-architect-agent` |
| `/aidlc-architecture-reviewer` | `aidlc-architecture-reviewer-agent` |
| `/aidlc-aws-platform` | `aidlc-aws-platform-agent` |
| `/aidlc-compliance` | `aidlc-compliance-agent` |
| `/aidlc-composer` | `aidlc-composer-agent` |
| `/aidlc-delivery` | `aidlc-delivery-agent` |
| `/aidlc-design` | `aidlc-design-agent` |
| `/aidlc-developer` | `aidlc-developer-agent` |
| `/aidlc-devsecops` | `aidlc-devsecops-agent` |
| `/aidlc-operations` | `aidlc-operations-agent` |
| `/aidlc-pipeline-deploy` | `aidlc-pipeline-deploy-agent` |
| `/aidlc-product` | `aidlc-product-agent` |
| `/aidlc-product-lead` | `aidlc-product-lead-agent` |
| `/aidlc-quality`, `/aidlc-testing` | `aidlc-quality-agent` |

The 14 agent profiles are also registered as Devin custom subagents
(`<plugin>:<agent-name>`), so they appear in the agent picker in addition to
the slash commands. Any other SDLC request is routed by intent via
`rules/aidlc-routing.md`.

## State, audit, gates, artifacts

Throughout execution the workflow maintains, in the project (never in the
plugin): `aidlc/aidlc-state.md` (state, format:
`knowledge/aidlc-shared/state-template.md`), `aidlc/audit.md`
(gate decisions and events, format: `knowledge/aidlc-shared/audit-format.md`),
per-stage artifacts under the intent record, and construction checkpoints.
Stages execute dynamically in INDEX order: a stage runs only after its
`requires_stage` prerequisites are complete, `condition`/`scopes` filtering is
announced, and every stage ends at its approval gate (HARD STOP). When the
Bun engine (`tools/aidlc.ts`) is available it performs this bookkeeping;
otherwise the conductor does it by hand using the same formats.

## Hooks

`hooks.json` registers AI-DLC lifecycle hooks for Devin events. Commands run
`scripts/aidlc-hook.sh <engine-hook>` which invokes
`scripts/aidlc-devin-adapter.ts` (Bun) to normalize the Devin payload to the
Claude Code shape the engine hooks expect, then calls
`tools/aidlc.ts engine hook <name>`. Hooks no-op when `bun` or an AI-DLC
project install is absent (Devin plugin hooks fail open).

## MCP

`.mcp.json` carries the AI-DLC optional integrations from the upstream Claude
harness: `context7` (needs `CONTEXT7_API_KEY`) and the AWS MCP servers via
`uvx`. Remove entries you do not use.

## Verification

- Upstream directories diffed against `core/` @ v2.11.5: identical (only
  plugin additions are `gates/README.md`, `SOURCE`, generated
  `aidlc-common/stages/INDEX.md`, `LICENSE`, and the `skills/`/`rules/`
  registration layer).
- `agents/` holds all 14 agent files; every agent has a same-named
  slash-command skill; `/aidlc-plugin` walks all 33 stages in INDEX order.
- `hooks.json`, `.mcp.json`, `.devin-plugin/plugin.json` parse as valid JSON.

## Updating from AI-DLC

```bash
scripts/sync-aidlc.sh [path-to-aidlc-workflows-checkout]
```

Re-copies `core/` to the plugin root, refreshes the upstream `skills/`
entries, and regenerates `aidlc-common/stages/INDEX.md`.

## License

AI-DLC content is MIT No Attribution (`LICENSE`).
