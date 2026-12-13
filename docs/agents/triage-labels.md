# Triage Labels

The skills speak in terms of five canonical triage roles. This file maps those roles to the actual label strings used on tasarma/shapelib-rs.

| Label in mattpocock/skills | Label in our tracker     | Meaning                                  |
| -------------------------- | ------------------------ | ---------------------------------------- |
| `needs-triage`             | `triage:needs-triage`    | Maintainer needs to evaluate this issue  |
| `needs-info`               | `triage:needs-info`      | Waiting on reporter for more information |
| `ready-for-agent`          | `triage:ready-for-agent` | Fully specified, ready for an AFK agent  |
| `ready-for-human`          | `triage:ready-for-human` | Requires human implementation            |
| `wontfix`                  | `wontfix`                | Will not be actioned                     |

When a skill mentions a role (e.g. "apply the AFK-ready triage label"), use the corresponding label string from this table.

## Groundwork-synced issues are out of scope

Never apply or remove these labels on issues that groundwork syncs (labels `epic`, `user-story`, `epic:EPIC-NNN`, or a `[US-NNN]` / `[EPIC-NNN]` title). `/groundwork:sync` overwrites their labels. A story's readiness lives in its file's `status` field in `docs/pm/stories/` (`draft` → `review` → `approved`), gated by `definition_of_ready` in `docs/pm/workflow.yaml`.

## Default to ready-for-human

This is a learning project: the owner implements the stories to practise the material. When an issue is ready, prefer `triage:ready-for-human`. Use `triage:ready-for-agent` only for chores the owner explicitly hands to an agent (for example tooling, CI tweaks, or doc fixes).
