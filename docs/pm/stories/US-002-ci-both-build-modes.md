---
id: US-002
title: Build and test both modes in CI
epic: EPIC-001
status: approved
priority: null
estimate: 3
tracker_id: "5"
tracker_url: "https://github.com/tasarma/shapelib-rs/issues/5"
---

## Story

**As a** Learner-developer
**I want** CI to build and test shapelib in the C mode and in the Rust-backed mode on every PR
**so that** no port can break either build without a red check

**Traces to:** EPIC-001 → F1 (In-scope item: "CI builds and runs ctest in both modes.")

## Context

`.github/workflows/ci.yml` has a `c-tests` job that builds and tests only the C library. It also has a `rust` job that runs `cargo clippy --workspace --all-targets -- -D warnings` with the workspace lints. This story adds the Rust-backed CMake build and ctest to CI.

From now on, the workspace lints gate the Rust code that CMake links into shapelib. That's the section 04 practice: lints catch unsafe-code mistakes before they reach the C callers.

Constraints that apply:
- The C tests pass after every story, in both builds.
- The Rust-backed build is Linux only. CI runs on ubuntu-latest.

## Learn first

- Book: chapter 3, section 04 "Clippy lints" (https://mainmatter.com/c-to-rust-migration-book/course/03_intermediate/00_readme)
- Exercise: migrating-c-to-rust/exercises/03_intermediate/04_clippy_lints
- Concept to apply here: the workspace lints run with `-D warnings` on the same code that CMake links, so a lint warning blocks the merge.

## Acceptance criteria

### AC1: CI runs the Rust-backed build
- **Given** a PR to master
- **When** CI runs
- **Then** a job on ubuntu-latest configures with `-DSHAPELIB_RUST=ON`, builds, and runs ctest

### AC2: CI keeps the C build
- **Given** a PR to master
- **When** CI runs
- **Then** the `c-tests` job still builds without `SHAPELIB_RUST` and runs ctest

### AC3: A failure in one mode fails the PR
- **Given** a change that breaks a ctest test in only one build mode
- **When** CI runs
- **Then** that mode's job fails
- **And** the PR shows a failed check

### AC4: A lint warning fails the PR
- **Given** a change that adds a clippy warning in `shapelib-ffi`
- **When** CI runs
- **Then** the clippy step fails with `-D warnings`

## Out of scope

- The dump-diff test: US-004.
- Windows and macOS jobs for the Rust mode: non-goal.
- New lints. The workspace lint set from commit 7e26d8b stays as it is.

## Depends on

- US-001

## Notes

- Estimate 3 includes the section 04 exercise.
- Check AC3 and AC4 once on a throwaway branch, and link the red runs in `docs/notes/US-002.md`.
