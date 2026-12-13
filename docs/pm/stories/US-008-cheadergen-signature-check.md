---
id: US-008
title: A generated header checks the Rust signatures against shapefil.h
epic: EPIC-002
status: approved
priority: null
estimate: 3
tracker_id: "11"
tracker_url: "https://github.com/tasarma/shapelib-rs/issues/11"
---

## Story

**As a** Learner-developer
**I want** CI to compare a header generated from the Rust exports with shapefil.h
**so that** a Rust function with the wrong C signature fails the build instead of corrupting memory at run time

**Traces to:** EPIC-002 → F2 (In-scope item: "A header generated with cheadergen checks the Rust signatures against shapefil.h.")

## Context

The linker matches symbols by name only. If a Rust `extern "C"` function has the wrong argument or return types, the build still links, and the bug shows up only at run time. A header that cheadergen generates from `shapelib-ffi` puts the Rust signatures next to shapefil.h. The C compiler then reports any mismatch.

shapefil.h stays the only public header. The generated header is only a check, and it is never installed.

Constraints that apply:
- shapefil.h stays the public C API.

## Learn first

- Book: chapter 3, section 01 "Rewrite a module" (https://mainmatter.com/c-to-rust-migration-book/course/03_intermediate/00_readme)
- Exercise: migrating-c-to-rust/exercises/03_intermediate/01_rewrite_a_module
- Concept to apply here: the module's C interface is a contract, and a tool should check both sides of it.

## Acceptance criteria

### AC1: The header is generated from the Rust exports
- **Given** the `shapelib-ffi` crate
- **When** the build runs cheadergen
- **Then** it writes a header that declares every function `shapelib-ffi` exports to C

### AC2: Matching signatures pass
- **Given** the generated header and shapefil.h
- **When** CI compiles a C file that includes both
- **Then** the compile succeeds

### AC3: A wrong signature fails the build
- **Given** a Rust export whose argument type differs from shapefil.h
- **When** CI compiles the check file
- **Then** the compile fails and names the function

## Out of scope

- Replacing or changing shapefil.h: non-goal.
- Installing the generated header.
- Checks for functions that later epics export. They join the check when EPIC-003 and EPIC-004 add them, without a new story.

## Depends on

- US-006

## Notes

- Check AC3 once on a throwaway branch, and link the red run in `docs/notes/US-008.md`.
- Estimate 3 includes learning cheadergen.
