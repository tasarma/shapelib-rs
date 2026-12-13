---
id: US-004
title: Diff shpdump and dbfdump output for every sample file
epic: EPIC-001
status: approved
priority: null
estimate: 5
tracker_id: "7"
tracker_url: "https://github.com/tasarma/shapelib-rs/issues/7"
---

## Story

**As a** Learner-developer
**I want** a test that compares the `shpdump` and `dbfdump` output of every sample file with checked-in golden files
**so that** a Rust port that changes the read behaviour fails in CI

**Traces to:** EPIC-001 → F1 (In-scope items: "A dump-diff test compares `shpdump` and `dbfdump` output for every file in `tests/shape_eg_data`, and runs in CI", "A list of the shape types in each sample file. A new sample file is added only if a shape type is missing.")

## Context

C and Rust can't both serve shapefil.h in one process. So parity is checked on whole tool output. The owner chose golden files: run `shpdump` and `dbfdump` once on the C build, and commit the output. A ctest test then diffs against those files in both build modes.

Two assumptions from the Core Idea are checked here:
- The sample data covers every shape type the port reads. The shape-type list shows it.
- The dump output covers enough behaviour. Compare it with the `dbf_test` and `shp_test` coverage. Write down any gaps, and don't fix them.

Constraints that apply:
- The C tests pass after every story, in both builds.

## Learn first

- Book: chapter 3, section 01 "Rewrite a module" (https://mainmatter.com/c-to-rust-migration-book/course/03_intermediate/00_readme)
- Exercise: migrating-c-to-rust/exercises/03_intermediate/01_rewrite_a_module
- Concept to apply here: when you swap a module, the tests that stay must see the same behaviour from both versions.

## Acceptance criteria

### AC1: Golden files come from the C build
- **Given** the C build
- **When** I run the documented command that generates the golden files
- **Then** a golden `shpdump` file exists for every `.shp` in `tests/shape_eg_data`, and a golden `dbfdump` file for every `.dbf`

### AC2: Dump-diff passes in both modes
- **Given** the golden files
- **When** ctest runs the dump-diff test with and without `SHAPELIB_RUST=ON`
- **Then** the test passes in both modes

### AC3: A difference fails the test
- **Given** a change that alters one value in the `shpdump` output
- **When** ctest runs the dump-diff test
- **Then** the test fails
- **And** the output names the sample file and shows the diff

### AC4: CI runs dump-diff in both modes
- **Given** a PR to master
- **When** CI runs
- **Then** both build-mode jobs from US-002 run the dump-diff test

### AC5: Every shape type has a sample file
- **Given** the shape-type list for each file in `tests/shape_eg_data`
- **When** I compare it with the `SHPT_*` types in shapefil.h
- **Then** every type has at least one sample file
- **And** if a type was missing, a new sample file for it is added and dump-diff covers it

### AC6: Coverage gaps are written down
- **Given** the dump output and the `dbf_test` and `shp_test` tests
- **When** I compare what they check
- **Then** the read behaviours that neither covers are listed in `docs/notes/US-004.md`

## Out of scope

- Fixing coverage gaps other than a missing shape type: the owner writes them down only.
- Comparing the two builds function by function: not possible in one process (Approach B, rejected).
- shptree and sbn sample data.

## Depends on

- US-002

## Notes

- At the size limit of 6 ACs. Kept as one story because the shape-type list is the check that dump-diff covers every type, and it has no use alone.
- A new sample file must be public domain or under a license that allows it in the repo.
- Estimate 5 includes no new exercise. Section 01 is done in US-001.
