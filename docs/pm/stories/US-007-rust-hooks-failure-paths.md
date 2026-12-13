---
id: US-007
title: Rust hooks fail the way the C hooks do
epic: EPIC-002
status: approved
priority: null
estimate: 3
tracker_id: "10"
tracker_url: "https://github.com/tasarma/shapelib-rs/issues/10"
---

## Story

**As a** Learner-developer
**I want** the Rust file hooks to report failures with the same return values as the C hooks
**so that** the C code that checks those values keeps working on the Rust-backed build

**Traces to:** EPIC-002 → F2 (In-scope item: "`SASetupDefaultHooks` fills `SAHooks` with Rust `SADF*` functions as `extern "C"` function pointers.")

## Context

The C hooks return what libc returns: `NULL` from `fopen`, a short count from `fread`, non-zero from `remove`. `SADError` prints the message and a newline to stderr. The DBF and SHP code checks these values, for example when `DBFOpen` gets a missing file. A Rust hook must never panic across the FFI boundary.

Constraints that apply:
- The C tests pass after every story, in both builds.

## Learn first

- Book: chapter 3, section 01 "Rewrite a module" (https://mainmatter.com/c-to-rust-migration-book/course/03_intermediate/00_readme)
- Exercise: migrating-c-to-rust/exercises/03_intermediate/01_rewrite_a_module
- Concept to apply here: a rewritten module must keep the C error contract that its callers depend on, not only the success path.

## Acceptance criteria

### AC1: Opening a missing file fails cleanly
- **Given** a build with `-DSHAPELIB_RUST=ON`
- **When** `DBFOpen` and `SHPOpen` get a path that doesn't exist
- **Then** both return `NULL`
- **And** the process doesn't crash

### AC2: Removing a missing file returns an error
- **Given** the Rust `Remove` hook
- **When** it gets a path that doesn't exist
- **Then** it returns non-zero, like `SADRemove`

### AC3: Reading past the end returns a short count
- **Given** an open file of 10 bytes
- **When** `FRead` asks for 20 one-byte items
- **Then** it returns 10
- **And** the next `FRead` returns 0

### AC4: The error hook writes to stderr
- **Given** the Rust `Error` hook
- **When** it gets the message "test message"
- **Then** stderr shows "test message" followed by a newline

### AC5: Atof matches C atof
- **Given** the `Atof` hook that the Rust `SASetupDefaultHooks` filled in
- **When** it gets "", "abc", "1e3" and " 12.5x"
- **Then** each result is the same as C `atof` for the same input

## Out of scope

- The success path for each hook: US-006.
- New error messages or error codes. The hooks keep the C behaviour.

## Depends on

- US-006

## Notes

- `Atof` points to `libc::atof` (owner's choice, 2026-12-12). AC5 checks that the pointer is set correctly.
- A panic in an `extern "C"` function aborts the process. Make sure no hook can panic.
