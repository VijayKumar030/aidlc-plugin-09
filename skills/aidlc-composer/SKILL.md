---
name: aidlc-composer
description: "AI-DLC composer agent: composes the minimum viable workflow for a request."
argument-hint: "[request]"
---

# aidlc-composer

Run the AI-DLC workflow with the `aidlc-composer-agent.md` agent only.

Let `<plugin>` be the directory two levels above this file. Read
`<plugin>/skills/aidlc/SKILL.md` and follow it as the AI-DLC conductor, but
route the request to agent `aidlc-composer-agent.md` only:

1. Read `<plugin>/agents/aidlc-composer-agent.md` in full and adopt it.
2. Pick the stage(s) in `<plugin>/aidlc-common/stages/INDEX.md`
   where `aidlc-composer-agent.md` is `lead_agent` (or the single stage the person names),
   respecting `requires_stage` order.
3. Run each stage per the conductor's Step 4a, ending at its approval gate.

Do not substitute a different agent and do not start the full workflow unless
the person asks for it.
