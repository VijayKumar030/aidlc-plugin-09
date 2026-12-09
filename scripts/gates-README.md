# AI-DLC Gates

Gates are defined by the AI-DLC protocols and stage frontmatter. This folder
does not restate them. It indexes where each gate lives so the conductor
loads the right file. Per-stage gate settings (reviewer, sensors) are listed
in `../stages/INDEX.md`.

| Gate | When it fires | Authoritative definition |
| --- | --- | --- |
| Approval gate (HARD STOP) | End of every stage | `../protocols/stage-protocol.md` §1 Approval Gates, §2 Completion Messages |
| Summary confirmation | Stages with `summary_confirmation: required` | `../protocols/stage-protocol-summary.md` |
| Reviewer gate | Stages with `reviewer:` set | `../protocols/stage-protocol-reviewer.md`, `../protocols/stage-protocol-reviewer-repair.md`, `../protocols/stage-protocol-reviewer-unit.md` |
| Sensor gate | Stages with `sensors:` set | `../protocols/stage-protocol-sensors.md`, sensor definitions in `sensors/` |
| Construction checkpoint | Per unit in Construction | `../protocols/stage-protocol-checkpoint.md`, `../protocols/stage-protocol-construction.md` |
| Phase boundary verification | Ideation→Inception, Inception→Construction, Construction→Operation | `../protocols/stage-protocol-governance.md` §13 |
| Loopback / revision | User requests changes at a gate | `../protocols/stage-protocol-loopback.md`, `../protocols/stage-protocol-recovery.md` |
