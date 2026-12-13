---
id: EPIC-003
title: Rust serves the DBF read path
status: draft
priority: 3
horizon: next
tracker_id: null
tracker_url: null
---

## Problem

**Traces to:** F3

The learner-developer needs real cases of out-parameters, error codes and C strings to practise book sections 05 to 08. The DBF read functions in dbfopen.c have all of them. The C write code that stays shares `DBFInfo` with them, so the port must keep the exact C layout.

## Outcome

With `SHAPELIB_RUST=ON`, Rust serves the DBF read functions behind the unchanged shapefil.h. The C write code still works on the same `DBFInfo` handle. Book sections 05, 06, 07 and 08 are practised and written up.

## Scope

**In:**
- `DBFOpen` and `DBFOpenLL` return a `DBFInfo` that the C write code can use.
- `DBFClose` runs in Rust and calls the C flush and header-update functions through FFI.
- Record and field counts, and the `DBFGetFieldInfo` out-parameters.
- `DBFGetFieldIndex` finds a field by name.
- `DBFRead*Attribute` for every field type.
- `DBFIsAttributeNULL` and `DBFIsRecordDeleted`.
- `DBFGetNativeFieldType` and `DBFGetCodePage`, with a rule for unknown field-type codes.

**Out:**
- Write support: `DBFWrite*` and the other write functions stay in C.
- Reading the DBF memo bit. shapelib never reads it.
- A safe, idiomatic Rust crate for outside users.
- Windows and macOS builds of the Rust mode.
- Copying book text or exercise code.

## Prioritization

Value-effort, ranked by relative judgment. The owner accepted these inputs on 2026-12-12.

- **Value:** high. It covers four book sections.
- **Effort:** large. It has many functions, and `DBFClose` calls back into C.
- **Priority:** 3 of 5. The number follows the build order.

## Success metrics

- With `SHAPELIB_RUST=ON`, the in-scope functions come from Rust, and `dbf_test`, `test1` to `test3` and dump-diff pass.
- Sections 05, 06, 07 and 08 each have a done story with a write-up note `docs/notes/US-NNN.md`.

## Stories

| In-scope item | Stories |
|---|---|
| | |
