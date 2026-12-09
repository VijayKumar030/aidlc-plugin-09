---
name: aidlc-plugin
description: "Run the complete AI-DLC lifecycle end-to-end: all 33 stages across the 5 phases (initialization, ideation, inception, construction, operation) with scope filtering, approval gates, state, audit and artifacts. Use for /aidlc-plugin or 'run the full AI-DLC workflow'."
argument-hint: "[scope | request]"
---

# aidlc-plugin — Full AI-DLC Lifecycle

Execute the complete 33-stage AI-DLC workflow for the person's request.

Let `<plugin>` be the directory two levels above this file. Read
`<plugin>/skills/aidlc/SKILL.md` (the AI-DLC conductor) and follow it exactly,
using its **Step 4b — Full workflow** path:

1. Run the three initialization stages (`workspace-scaffold`,
   `workspace-detection`, `state-init` — `lead_agent: orchestrator`, you run
   them directly), then `scope-definition` fixes the scope. Scope files are
   `<plugin>/scopes/`.
2. Walk every stage in `<plugin>/aidlc-common/stages/INDEX.md`
   order — all 33 stages across initialization, ideation, inception,
   construction and operation. For each stage: skip it only if `scopes:`
   excludes the chosen scope or its `condition` does not hold (say so in one
   line); otherwise run conductor Step 4a. Never start a stage before the
   previous gate is approved, and never skip a mandatory step.
3. At each phase boundary run `stage-protocol-governance.md` §13.
4. Construction stages with `for_each: unit-of-work` repeat per unit
   (`stage-protocol-construction.md`, `stage-protocol-checkpoint.md`).

Maintain state, audit, approvals, checkpoints and artifacts throughout
(`aidlc/aidlc-state.md`, `aidlc/audit.md` in the project). Each stage ends at
its approval gate — HARD STOP until the person decides. Invoke the exact
`lead_agent` named by each stage; do not reroute to other agents, skills or
workflows.
