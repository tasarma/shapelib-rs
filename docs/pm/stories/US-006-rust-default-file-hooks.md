---
id: US-006
title: Rust serves the default file hooks
epic: EPIC-002
status: approved
priority: null
estimate: 5
tracker_id: "9"
tracker_url: "https://github.com/tasarma/shapelib-rs/issues/9"
---

## Story

**As a** Learner-developer
**I want** Rust to provide `SASetupDefaultHooks` and the default file functions behind `SAHooks`
**so that** the first real shapelib module runs from Rust while the C code that uses it doesn't change

**Traces to:** EPIC-002 → F2 (In-scope items: "Checked-in bindgen bindings for the shapefil.h structs, with layout tests.", "`SASetupDefaultHooks` fills `SAHooks` with Rust `SADF*` functions as `extern "C"` function pointers.", "With `SHAPELIB_RUST=ON`, the build doesn't compile safileio.c, and ctest and dump-diff pass.")

## Context

safileio.c is 187 lines. On Linux it builds `SASetupDefaultHooks` and nine `static` functions: `SADFOpen`, `SADFRead`, `SADFWrite`, `SADFSeek`, `SADFTell`, `SADFFlush`, `SADFClose`, `SADRemove` and `SADError`. `Atof` points to libc `atof`. `SASetupUtf8Hooks` only compiles on Windows.

Every other module reaches files through `SAHooks`. So, after this story, the DBF and SHP code that stays in C runs its file I/O through Rust.

Rust needs the `SAHooks` layout, so this story checks in bindgen bindings for shapefil.h. bindgen generates layout tests for every struct, including `SHPInfo`, `DBFInfo` and `SHPObject`, which EPIC-003 and EPIC-004 use. The Core Idea says the bindings are checked in.

This story handles the success path. US-007 handles the failure paths.

Constraints that apply:
- shapefil.h stays the public C API.
- The C tests pass after every story, in both builds.
- The Rust-backed build is Linux only.

## Learn first

- Book: chapter 3, section 01 "Rewrite a module" (https://mainmatter.com/c-to-rust-migration-book/course/03_intermediate/00_readme)
- Exercise: migrating-c-to-rust/exercises/03_intermediate/01_rewrite_a_module
- Concept to apply here: replace a whole C module with Rust that exports the same symbols, so its C callers don't change.

## Acceptance criteria

### AC1: Bindings are checked in and reproducible
- **Given** the checked-in bindgen bindings for shapefil.h
- **When** I run the documented command that generates them again
- **Then** the output is the same as the checked-in file

### AC2: Layout tests pass
- **Given** the bindings
- **When** I run `cargo test --workspace`
- **Then** the layout tests pass for every shapefil.h struct

### AC3: The Rust build drops safileio.c
- **Given** a build with `-DSHAPELIB_RUST=ON`
- **When** I list the C sources that CMake compiles
- **Then** safileio.c is not in the list
- **And** `SASetupDefaultHooks` in the shapelib library comes from the Rust staticlib

### AC4: The C tests and dump-diff pass on the Rust hooks
- **Given** a build with `-DSHAPELIB_RUST=ON`
- **When** CI runs ctest and the dump-diff test
- **Then** every test passes

### AC5: Every hook works on a real file
- **Given** hooks that the Rust `SASetupDefaultHooks` filled in
- **When** a Rust test opens a temp file, then writes, flushes, seeks, tells, reads, closes and removes it through the hook pointers
- **Then** each call returns the same values as the C hooks for the same steps

## Out of scope

- Failure paths (missing file, read past EOF, `Error` output): US-007.
- The cheadergen signature check: US-008.
- `SASetupUtf8Hooks`: non-goal, Windows only.
- Changes to shapefil.h.

## Depends on

- US-003
- US-004

## Notes

- Kept as one story because the `SADF*` functions are `static` in C, so they can't move one at a time. The bindings alone would be a setup story that nothing uses.
- `Atof` points to `libc::atof`. The owner chose this on 2026-12-12: there is nothing to port, and the behaviour stays the same.
- The default build still compiles safileio.c.
- Estimate 5 assumes the section 01 exercise is done in US-001.
