---
id: US-003
title: Split shpopen.c and dbfopen.c into read and write files
epic: EPIC-001
status: approved
priority: null
estimate: 3
tracker_id: "6"
tracker_url: "https://github.com/tasarma/shapelib-rs/issues/6"
---

## Story

**As a** Learner-developer
**I want** the read functions of shpopen.c and dbfopen.c in their own C files
**so that** a later story can swap only the read half to Rust

**Traces to:** EPIC-001 → F1 (In-scope item: "shpopen.c and dbfopen.c are split into read and write files, and the C build passes ctest as before.")

## Context

Approach A from the Core Idea swaps whole files in the build. Today the read and write code share one file per format. After this story, CMake lists the read files in their own source list. EPIC-003 and EPIC-004 then replace that list with Rust when `SHAPELIB_RUST=ON`.

The Core Idea leaves the file names to the builder. Shared private helpers stay in a file that both halves can use.

The `main.yml` workflow still builds shapelib with autotools and with CMake on several platforms. `Makefile.am` and `makefile.vc` must list the new files too.

Constraints that apply:
- shapefil.h stays the public C API.
- The C tests pass after every story, in both builds.
- Keep LICENSE-MIT and LICENSE-LGPL, and the license headers in the moved code.

## Learn first

- Book: chapter 3, section 01 "Rewrite a module" (https://mainmatter.com/c-to-rust-migration-book/course/03_intermediate/00_readme)
- Exercise: migrating-c-to-rust/exercises/03_intermediate/01_rewrite_a_module
- Concept to apply here: draw the module boundary so the part you port has a small, clear interface to the part that stays.

## Acceptance criteria

### AC1: Read and write code live in separate files
- **Given** the split files
- **When** I look for the in-scope read functions of EPIC-003 and EPIC-004
- **Then** each one is in a read file
- **And** no write function is in a read file

### AC2: CMake has a separate list of read sources
- **Given** the CMake build
- **When** I read the shapelib target sources
- **Then** the read files are in their own list, which a later story can replace with the Rust staticlib

### AC3: Both CMake modes pass
- **Given** the split
- **When** CI builds with and without `SHAPELIB_RUST=ON`
- **Then** ctest passes in both modes

### AC4: The other build systems still build
- **Given** the split
- **When** the `main.yml` jobs run autotools and CMake
- **Then** they build and pass their checks as before

## Out of scope

- Porting any read function to Rust: EPIC-003 and EPIC-004.
- Changes to behaviour. This story only moves code.
- shptree.c and sbnsearch.c: not split.

## Depends on

- US-002

## Notes

- Kept as one story because the two splits are the same change, with the same acceptance criteria.
- Estimate 3 assumes the section 01 exercise is already done in US-001.
- Review with `git diff --color-moved` so moved lines stand out from changed lines.
