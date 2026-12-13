---
id: EPIC-002
title: Rust serves safileio.c
status: approved
priority: 4
horizon: now
tracker_id: "3"
tracker_url: "https://github.com/tasarma/shapelib-rs/issues/3"
---

## Problem

**Traces to:** F2

The learner-developer has the two-build safety net but no C module served by Rust yet. safileio.c is 187 lines and self-contained, and every other module uses it through `SAHooks`. It is the smallest real module that proves the swap end to end.

## Outcome

With `SHAPELIB_RUST=ON`, Rust provides the default file hooks and the build no longer compiles safileio.c. The C code that stays uses the Rust functions through `SAHooks` and doesn't notice the change. Book section 01 is practised on real code and written up.

## Scope

**In:**
- Checked-in bindgen bindings for the shapefil.h structs, with layout tests.
- `SASetupDefaultHooks` fills `SAHooks` with Rust `SADF*` functions as `extern "C"` function pointers.
- A header generated with cheadergen checks the Rust signatures against shapefil.h.
- With `SHAPELIB_RUST=ON`, the build doesn't compile safileio.c, and ctest and dump-diff pass.

**Out:**
- `SASetupUtf8Hooks` and other Windows UTF-8 hooks.
- Changes to shapefil.h. The cheadergen output only checks it.
- The DBF and SHP read functions. EPIC-003 and EPIC-004 port them.
- Copying book text or exercise code.

## Prioritization

Value-effort, ranked by relative judgment. The owner accepted these inputs on 2026-12-12.

- **Value:** high. It proves the swap end to end, and F3 and F4 use the hooks.
- **Effort:** small. The module is 187 lines.
- **Priority:** 4 of 5. The number follows the build order.

## Success metrics

- With `SHAPELIB_RUST=ON`, safileio.c is not in the build, and ctest and dump-diff pass in CI.
- The layout tests pass for every bindgen'd struct.
- Each story in this epic has a write-up note `docs/notes/US-NNN.md`.

## Stories

| In-scope item | Stories |
|---|---|
| Checked-in bindgen bindings for the shapefil.h structs, with layout tests. | US-006 |
| `SASetupDefaultHooks` fills `SAHooks` with Rust `SADF*` functions as `extern "C"` function pointers. | US-006, US-007 |
| A header generated with cheadergen checks the Rust signatures against shapefil.h. | US-008 |
| With `SHAPELIB_RUST=ON`, the build doesn't compile safileio.c, and ctest and dump-diff pass. | US-006 |
