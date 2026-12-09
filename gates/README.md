# AI-DLC Gates

Gates are defined by the AI-DLC protocols and stage frontmatter. This folder
does not restate them. It indexes where each gate lives so the conductor
loads the right file. Per-stage gate settings (reviewer, sensors) are listed
in `../aidlc-common/stages/INDEX.md`.

| Gate | When it fires | Authoritative definition |
| --- | --- | --- |
| Approval gate (HARD STOP) | End of every stage | `../aidlc-common/protocols/stage-protocol.md` §1 Approval Gates, §2 Completion Messages |
| Summary confirmation | Stages with `summary_confirmation: required` | `../aidlc-common/protocols/stage-protocol-summary.md` |
| Reviewer gate | Stages with `reviewer:` set | `../aidlc-common/protocols/stage-protocol-reviewer.md`, `../aidlc-common/protocols/stage-protocol-reviewer-repair.md`, `../aidlc-common/protocols/stage-protocol-reviewer-unit.md` |
| Sensor gate | Stages with `sensors:` set | `../aidlc-common/protocols/stage-protocol-sensors.md`, sensor definitions in `../sensors/` |
| Construction checkpoint | Per unit in Construction | `../aidlc-common/protocols/stage-protocol-checkpoint.md`, `../aidlc-common/protocols/stage-protocol-construction.md` |
| Phase boundary verification | Ideation→Inception, Inception→Construction, Construction→Operation | `../aidlc-common/protocols/stage-protocol-governance.md` §13 |
| Loopback / revision | User requests changes at a gate | `../aidlc-common/protocols/stage-protocol-loopback.md`, `../aidlc-common/protocols/stage-protocol-recovery.md` |
