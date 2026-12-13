---
id: US-001
title: Link the Rust staticlib into shapelib with SHAPELIB_RUST=ON
epic: EPIC-001
status: approved
priority: null
estimate: 5
tracker_id: "4"
tracker_url: "https://github.com/tasarma/shapelib-rs/issues/4"
---

## Story

**As a** Learner-developer
**I want** a CMake option that links the Rust staticlib into shapelib
**so that** every later port is a one-line swap in the build

**Traces to:** EPIC-001 → F1 (In-scope items: "`SHAPELIB_RUST=ON` links the Rust staticlib into shapelib", "The stray `src/main.rs` is removed")

## Context

This is the walking skeleton for the epic. No C function moves to Rust yet. The story proves that CMake can build the `shapelib-ffi` staticlib with cargo and link it into shapelib, while the default build stays pure C.

The Core Idea leaves the method to the builder: a CMake custom command or Corrosion. Write the choice and the reason in the write-up.

`src/main.rs` is a leftover "Hello, world!" binary at the repo root. The workspace builds only `crates/*`, so the file does nothing. Remove it here, because this story sets up the Rust side of the build.

Constraints that apply:
- shapefil.h stays the public C API.
- The Rust-backed build is Linux only.

## Learn first

- Book: chapter 3, section 01 "Rewrite a module" (https://mainmatter.com/c-to-rust-migration-book/course/03_intermediate/00_readme)
- Exercise: migrating-c-to-rust/exercises/03_intermediate/01_rewrite_a_module
- Concept to apply here: the build decides which language serves a module, and the C side doesn't change.

## Acceptance criteria

### AC1: Default build stays pure C
- **Given** a clean checkout
- **When** I configure and build with CMake and no `SHAPELIB_RUST` option
- **Then** cargo doesn't run
- **And** ctest passes as before

### AC2: Rust mode builds and links the staticlib
- **Given** a clean checkout on Linux
- **When** I configure with `-DSHAPELIB_RUST=ON` and build
- **Then** CMake runs cargo to build the `shapelib-ffi` staticlib
- **And** the shapelib library links it

### AC3: Rust mode passes the C tests
- **Given** a build with `-DSHAPELIB_RUST=ON`
- **When** I run ctest
- **Then** every test passes

### AC4: The stray binary is gone
- **Given** the repo after this change
- **When** I list the files at the repo root
- **Then** `src/main.rs` doesn't exist
- **And** `cargo build --workspace` still succeeds

## Out of scope

- CI jobs for the Rust mode: US-002.
- Splitting shpopen.c and dbfopen.c: US-003.
- Porting any C function to Rust: EPIC-002.
- Windows and macOS builds of the Rust mode: non-goal.

## Depends on

- None

## Notes

- Estimate 5 includes the section 01 exercise.
- Write the CMake method (custom command or Corrosion) and the reason in `docs/notes/US-001.md`.
- Nothing references the Rust archive yet, so the linker would drop it from `libshp.so`. To keep it, `shapelib-ffi` exports a no-op marker `shapelib_rust_linked`, and in Rust mode the link adds `-Wl,-u,shapelib_rust_linked`. `tests/build_modes_test.sh` (`just build-modes-test`) checks that `nm -D --defined-only libshp.so` lists the marker in Rust mode and doesn't list it in the default mode.
- The ctest runs in `tests/build_modes_test.sh` skip `shp_bench`. It is a slow benchmark, not a correctness test, and `just bench-c` runs it.
- Implemented with a CMake custom target, not Corrosion. The reason is in `docs/notes/US-001.md`.
- Remove the marker and the `-u` link option once the first real C function (from safileio.c, EPIC-002) moves to Rust. Then change the marker check in `tests/build_modes_test.sh` to look for that function's symbol.
