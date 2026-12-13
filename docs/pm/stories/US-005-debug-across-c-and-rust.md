---
id: US-005
title: Step through C and Rust in one gdb or lldb session
epic: EPIC-001
status: approved
priority: null
estimate: 3
tracker_id: "8"
tracker_url: "https://github.com/tasarma/shapelib-rs/issues/8"
---

## Story

**As a** Learner-developer
**I want** a documented debug build of the Rust-backed shapelib
**so that** I can step from C into Rust and back in one debugger session when a port fails

**Traces to:** EPIC-001 → F1 (In-scope item: "A documented debug build for stepping across C and Rust in gdb or lldb.")

## Context

The workspace sets `debug = true` in the release profile. The CMake build still needs a debug configuration that builds the staticlib with symbols and keeps the C symbols too. Later ports, mainly the allocator and close-function work in EPIC-004, will need this.

Constraints that apply:
- The Rust-backed build is Linux only.

## Learn first

- Book: chapter 3, section 03 "lldb and gdb" (https://mainmatter.com/c-to-rust-migration-book/course/03_intermediate/00_readme)
- Exercise: migrating-c-to-rust/exercises/03_intermediate/03_lldb_gdb
- Concept to apply here: one debugger session can step across the FFI boundary when both sides have symbols.

## Acceptance criteria

### AC1: The debug build is documented
- **Given** the repo docs
- **When** I follow the documented steps
- **Then** I get a Debug build with `-DSHAPELIB_RUST=ON` that has symbols for the C and the Rust code

### AC2: Breakpoints in C and Rust are both hit
- **Given** the debug build and a sample file from `tests/shape_eg_data`
- **When** I run `shpdump` in gdb or lldb with a breakpoint in a C function and one in a Rust function of `shapelib-ffi`
- **Then** the debugger stops at both breakpoints in one session

### AC3: Rust values are readable
- **Given** the debugger stopped in a Rust function
- **When** I print a local variable
- **Then** the debugger shows its value with Rust type names

## Out of scope

- IDE debugger setup.
- Windows and macOS debuggers: non-goal.

## Depends on

- US-001
- US-006

## Notes

- Depends on US-006 because it is the first story where C calls a Rust function. Before it, AC2 can't pass. Use a Rust `SADF*` hook as the Rust breakpoint.
- Estimate 3 includes the section 03 exercise.
