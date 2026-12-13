---
id: EPIC-004
title: Rust serves the SHP read path
status: draft
priority: 2
horizon: next
tracker_id: null
tracker_url: null
---

## Problem

**Traces to:** F4

The learner-developer needs real cases of mixed allocators, loops over records and unsafe code checked by Miri, for book sections 02, 09 and 10. The SHP read functions in shpopen.c have them. `SHPDestroyObject` also frees objects that C's `SHPCreateObject` makes, so C and Rust must agree on one allocator.

## Outcome

With `SHAPELIB_RUST=ON`, Rust serves the SHP read functions behind the unchanged shapefil.h. Objects from Rust and from C can be freed by either side. Miri checks the Rust read code. Book sections 02, 09 and 10 are practised and written up, and the type-name functions add a second case for section 08.

## Scope

**In:**
- `SHPOpen`, `SHPOpenLL` and `SHPOpenLLEx` return an `SHPInfo` that the C write code can use.
- `SHPGetInfo`.
- `SHPReadObject` in normal and fast mode, with arrays from libc `malloc`.
- `SHPDestroyObject` frees objects that C and Rust create.
- `SHPClose` calls `SHPWriteHeader` through FFI.
- `SHPTypeName` and `SHPPartTypeName`, with a rule for unknown shape-type codes.
- Miri runs on the Rust read code.

**Out:**
- Write support: `SHPWriteObject` and `SHPCreate*` stay in C.
- shptree.c (F5). It is in Later.
- sbnsearch.c and the contrib/ tools.
- The Rust-vs-C benchmark. EPIC-005 does it.
- Copying book text or exercise code.

## Prioritization

Value-effort, ranked by relative judgment. The owner accepted these inputs on 2026-12-12.

- **Value:** high. It covers three book sections and the allocator risk.
- **Effort:** large.
- **Priority:** 2 of 5. The number follows the build order.

## Success metrics

- With `SHAPELIB_RUST=ON`, the in-scope functions come from Rust, and `shp_test` and dump-diff pass.
- The Miri job passes on the Rust read code.
- Sections 02, 09 and 10 each have a done story with a write-up note `docs/notes/US-NNN.md`.

## Stories

| In-scope item | Stories |
|---|---|
| | |
