---
description: "AI-DLC method memory: the standing practices every AI-DLC agent follows, kept per-space under aidlc/spaces/<space>/memory/ in the project. Use whenever running an AI-DLC stage or whenever the aidlc conductor/agents are active."
trigger: model_decision
---

# AI-DLC Method Memory

AI-DLC keeps its method (org/team/project practices and per-phase rules) as
files in the project's `aidlc/spaces/<space>/memory/` tree — the single
hand-editable source of truth. Engine-managed copies live under
`aidlc/active-memory/`.

When running any AI-DLC stage:

1. Locate the active space's memory: `aidlc/spaces/<space>/memory/org.md`,
   `team.md`, `project.md`, and `phases/<phase>.md` for the current phase.
   If `aidlc/active-memory/` exists, prefer it — it is the engine-refreshed
   copy of the active space.
2. Read the memory files for the current phase before doing stage work and
   follow them as standing practices.
3. Never edit memory files directly during a stage; learnings are captured
   through the stage protocol's learnings step.

The plugin's own copies of the memory templates live at
`memory/` (reference only — the project's space memory wins).
