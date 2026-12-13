# Domain Docs

How the engineering skills should consume this repo's domain documentation when exploring the codebase.

## Before exploring, read these

- **`docs/pm/glossary.md`**: the project glossary. It is shared with the groundwork plugin (`glossary:` in `docs/pm/workflow.yaml`). This repo has **no root `GLOSSARY.md`**, so don't create one.
- **`docs/pm/core-idea.md`** and the relevant epic/story in `docs/pm/` when the work touches a planned item.
- **`docs/adr/`**: read ADRs that touch the area you're about to work in.

If any of these files don't exist, **proceed silently**. Don't flag their absence; don't suggest creating them upfront. The `/domain-modeling` skill (reached via `/grill-with-docs` and `/improve-codebase-architecture`) creates them lazily when terms or decisions actually get resolved.

## File structure

Single-context repo:

```
/
├── docs/
│   ├── pm/
│   │   ├── glossary.md        ← the glossary (groundwork format)
│   │   ├── core-idea.md
│   │   ├── epics/ stories/
│   │   └── workflow.yaml
│   └── adr/
│       └── 0001-....md
├── crates/
│   ├── shapelib-core/
│   └── shapelib-ffi/
└── *.c, shapefil.h            ← the C library being migrated
```

## Glossary format

`docs/pm/glossary.md` is a table with the columns **Term | Definition | Do not use**. When `/domain-modeling` adds or sharpens a term, add or edit a row in that table. Keep the table format, because groundwork's `/groundwork:style-check` parses it. Separate the "Do not use" words with commas.

## Use the glossary's vocabulary

When your output names a domain concept (in an issue title, a story, a refactor proposal, a hypothesis, a test name), write the **Term** exactly as the glossary shows it. Never use a word from its **Do not use** column.

If the concept you need isn't in the glossary yet, that's a signal: either you're inventing language the project doesn't use (reconsider) or there's a real gap (note it for `/domain-modeling`).

## Writing style

`docs/pm/workflow.yaml` sets `writing_style: plain-english`. Write issues, stories and ADRs in plain English: short sentences and common words. Run `/groundwork:style-check` on planning docs.

## Flag ADR conflicts

If your output contradicts an existing ADR, surface it explicitly rather than silently overriding:

> _Contradicts ADR-0007 (checked-in bindgen bindings), but worth reopening because…_
