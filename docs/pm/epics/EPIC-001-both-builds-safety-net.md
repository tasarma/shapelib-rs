---
id: EPIC-001
title: Every C-to-Rust swap is checked in both builds
status: approved
priority: 5
horizon: now
tracker_id: "2"
tracker_url: "https://github.com/tasarma/shapelib-rs/issues/2"
---

## Problem

**Traces to:** F1

The learner-developer wants to move shapelib modules from C to Rust one at a time. Today nothing checks that a swap keeps the behaviour. The CMake build has no Rust mode, CI builds only the C library, and shpopen.c and dbfopen.c mix read and write code in one file. Without a safety net, every port is a guess.

## Outcome

One CMake option swaps the read files from C to Rust. CI builds and tests both modes on every PR. A dump-diff test shows the same `shpdump` and `dbfdump` output in both builds. The owner can step through C and Rust code in one debugger session. Book sections 01, 03 and 04 are practised and written up.

## Scope

**In:**
- shpopen.c and dbfopen.c are split into read and write files, and the C build passes ctest as before.
- `SHAPELIB_RUST=ON` links the Rust staticlib into shapelib.
- CI builds and runs ctest in both modes.
- A dump-diff test compares `shpdump` and `dbfdump` output for every file in `tests/shape_eg_data`, and runs in CI.
- A list of the shape types in each sample file. A new sample file is added only if a shape type is missing.
- A documented debug build for stepping across C and Rust in gdb or lldb.
- The stray `src/main.rs` is removed.

**Out:**
- Porting any C function to Rust. EPIC-002 is the first port.
- Fixing coverage gaps other than a missing shape type. The owner writes them down only.
- Windows and macOS builds of the Rust mode. The Rust mode is Linux only.
- Changes to shapefil.h, LICENSE-MIT or LICENSE-LGPL.
- Copying book text or exercise code.

## Prioritization

Value-effort, ranked by relative judgment. The owner accepted these inputs on 2026-12-12.

- **Value:** high. Every later story depends on it. The file splits and the CMake changes are the biggest unknown.
- **Effort:** medium.
- **Priority:** 5 of 5. The number follows the build order, so this epic comes first.

## Success metrics

- CI is green in both build modes.
- The dump-diff test runs in CI over every file in `tests/shape_eg_data`.
- Each story in this epic has a write-up note `docs/notes/US-NNN.md`.

## Stories

| In-scope item | Stories |
|---|---|
| shpopen.c and dbfopen.c are split into read and write files, and the C build passes ctest as before. | US-003 |
| `SHAPELIB_RUST=ON` links the Rust staticlib into shapelib. | US-001 |
| CI builds and runs ctest in both modes. | US-002 |
| A dump-diff test compares `shpdump` and `dbfdump` output for every file in `tests/shape_eg_data`, and runs in CI. | US-004 |
| A list of the shape types in each sample file. A new sample file is added only if a shape type is missing. | US-004 |
| A documented debug build for stepping across C and Rust in gdb or lldb. | US-005 |
| The stray `src/main.rs` is removed. | US-001 |
