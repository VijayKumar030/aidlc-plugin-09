# AI-DLC Plugin

AI-DLC workflow for Devin, synced from `awslabs/aidlc-workflows` tag `v2.11.5`
(`scripts/sync-aidlc.sh`). Upstream `core/` files live at the plugin root in
their original harness layout (`agents/`, `aidlc-common/`, `hooks/`,
`knowledge/`, `memory/`, `scopes/`, `sensors/`, `templates/`, `tools/`) and are
the source of truth — never edit them by hand. `skills/` and `rules/` are the
Devin registration layer (conductor, per-agent slash-command wrappers, rules).

## Global workflow rules

1. **Use the conductor.** For any SDLC request (requirements, design,
   architecture, review, code, test, security, deploy, operate, compliance,
   delivery) or any `/aidlc*` command, use the `aidlc` skill
   (`skills/aidlc/SKILL.md`). The per-area skills under `skills/` are thin
   routers into the same conductor.
2. **Determine the stage, then route.** Map the request to an AI-DLC phase and
   stage, then select the agent with `rules/aidlc-routing.md`. The stage's
   `lead_agent` in `aidlc-common/stages/INDEX.md` wins over intent matching.
3. **One agent per bounded request.** Run only the selected agent. Only the
   conductor dispatches agents; agents never call each other.
4. **Enforce progression.** Before a stage runs, its `requires_stage`
   prerequisites must be complete or their artifacts must already exist. If
   they are missing, say which ones and offer to run them first or to proceed
   anyway at the person's risk.
5. **Enforce gates.** Every stage ends at its approval gate
   (`gates/README.md`). Stop and wait for the person's decision.
   Never approve on their behalf and never skip a gate silently.
6. **Report missing files.** If a referenced AI-DLC file is missing, give the
   exact expected path. Do not guess its content.
