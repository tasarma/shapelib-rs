---
product: shapelib-rs
status: approved
approved: 2026-12-12
updated: 2026-12-12
verdict: narrowed
---

# Core Idea: shapelib-rs

## Problem

The owner applies for Rust systems roles. Two gaps show in those applications: hands-on C/Rust FFI, and incremental migration of a real C code base. Chapters 1 and 2 of the Mainmatter "C to Rust Migration Book" gave the theory. The owner has no practice on real C code yet, and no public evidence of the skill.

## Target users

- Learner-developer (the owner). Goal: understand each concept of the book's chapter 3, apply it to real C code, and show the result in a short write-up.
- Secondary reader: hiring managers who read the write-ups on the owner's website.

## Core value proposition

The owner practises each chapter 3 concept on a real, widely used C library (shapelib), not on a toy. Each step leaves a working build and a public write-up as evidence.

## Product goal

Within 5 part-time weeks (a hard stop), the read paths of safileio.c, dbfopen.c and shpopen.c run from Rust behind the unchanged shapefil.h, and every chapter 3 section (01 to 11) has at least one done story with a write-up.

## Success metrics

- 11 of 11 chapter 3 sections are covered by at least one done story, each with a write-up note `docs/notes/US-NNN.md` in the implementation repo.
- The Rust-backed build (`SHAPELIB_RUST=ON`) passes all `ctest` tests and the dump-diff test, and Rust serves the in-scope read functions.
- The section 11 write-up records and explains a Rust-vs-C benchmark result for the SHP read path.

## Feasibility verdict

**Verdict:** narrowed

The idea holds once shptree.c moves out of the MVP. Five features at "read, exercise, port, write up" per story don't fit in 5 weeks. The owner chose to move F5 (shptree) to Later and keep the time box.

Biggest technical risk: the C handle structs (`SHPInfo`, `DBFInfo`, `SHPObject`) are public in shapefil.h, and the C write code that stays reads and changes them. So Rust must:
- work on their exact C layout,
- allocate with libc `malloc` where C frees,
- call back into C from the close functions. `SHPClose` calls `SHPWriteHeader`. `DBFClose` calls `DBFFlushRecord` and `DBFUpdateHeader`.

External dependencies: the Mainmatter course and its exercise repo (github.com/mainmatter/migrating-c-to-rust), and GitHub Actions. No runtime APIs.

| Part of the idea | Verdict | Reason and evidence | Alternative |
|---|---|---|---|
| F1 baseline and safety net | narrow | Commit 7e26d8b already has the CMake build, ctest in CI, the C bench baseline, workspace lints with `-D warnings`, a Miri job and cargo-deny. Still missing: file splits, Rust linked into CMake, two-build CI, dump-diff test | Build only the missing parts |
| F2 safileio.c | keep | 187 lines, small and self-contained. Every other module uses it through `SAHooks`. A good first module | None |
| F3 DBF read path | keep | Real cases for out-parameters, error codes and strings | None |
| F4 SHP read path | keep | Real cases for allocators, loops and iterators, Miri and benchmarking | None |
| F5 shptree.c | defer | Time budget. No ctest covers shptree today, so it needs new tests first | The roadmap puts it in Later |
| Section 08 bit flags | narrow | The read paths have no bitmask. `SHPT_*` codes are a numbered list (Z = +10, M = +20). shapelib never reads the DBF memo bit | A "read only" story plus the unknown-value rule for shape-type and DBF field-type codes |
| Section 11 benchmarking | narrow | `shp_bench` (Google Benchmark) only reads every SHP record, on 2.1 MB of sample data. No shptree benchmark exists | Build the same `shp_bench` against the C library and the Rust-backed library |

## Approaches

| Approach | Trade-off | Picked |
|---|---|---|
| A. Swap the module in the build. Split shpopen.c and dbfopen.c into read and write files. The CMake option `SHAPELIB_RUST=ON` builds the read files from the Rust staticlib. Rust works on bindgen'd C structs. CI builds both ways and diffs `shpdump`/`dbfdump` output | Rust backs shapefil.h after each story, and this matches the book's section 01 exercise. Parity is checked on whole tool output, not function by function, because both versions can't live in one process | yes |
| B. Side by side. Rust exports `rs_*` names, tests compare C and Rust in one process, and a final story renames them | Fine-grained parity and no C refactor. But Rust doesn't back shapefil.h until the end, which weakens the incremental-migration story | no |
| C. Rust-owned opaque handles | Idiomatic. But the C write code reads the structs, so this forces a port of the write paths, which are out of scope | ruled out |

The owner picked A because it matches the book's chapter 3 exercise and the rule that C tests pass after every story.

## MVP boundaries

| Id | Feature | User | Value | Done when | Priority | Status |
|---|---|---|---|---|---|---|
| F1 | Baseline and safety net: split shpopen.c and dbfopen.c into read and write files, add a CMake option `SHAPELIB_RUST` that links the Rust staticlib, build and test both ways in CI, add a dump-diff test over every file in `tests/shape_eg_data`, document a debug build for gdb/lldb, remove the stray `src/main.rs` | Learner-developer | Every later story gets a safety net and a one-line swap | CI is green in both build modes, and the dump-diff test runs in CI | must | active |
| F2 | First module, safileio.c: Rust default hooks (`SASetupDefaultHooks` and the `SADF*` functions) as `extern "C"` function pointers in `SAHooks`. A header generated with cheadergen checks the signatures | Learner-developer | The first real C module that Rust serves. Practises the module swap | With `SHAPELIB_RUST=ON`, the build no longer compiles safileio.c, and ctest and dump-diff pass | must | active |
| F3 | DBF read path: `DBFOpen`/`DBFOpenLL`, the counts, `DBFGetFieldInfo`, `DBFGetNativeFieldType`, `DBFGetFieldIndex`, `DBFRead*Attribute`, `DBFIsAttributeNULL`, `DBFIsRecordDeleted`, `DBFGetCodePage`, `DBFClose` | Learner-developer | Practises out-parameters, error codes and strings | With `SHAPELIB_RUST=ON`, these functions come from Rust, and `dbf_test`, `test1`–`test3` and dump-diff pass | must | active |
| F4 | SHP read path: `SHPOpen`/`SHPOpenLL`/`SHPOpenLLEx`, `SHPGetInfo`, `SHPReadObject` (fast mode too), `SHPDestroyObject`, `SHPClose`, `SHPTypeName`, `SHPPartTypeName`, and a Rust-vs-C benchmark | Learner-developer | Practises allocators, iterators, Miri and benchmarking | With `SHAPELIB_RUST=ON`, these functions come from Rust, `shp_test` and dump-diff pass, and the `shp_bench` numbers for both builds are recorded | must | active |
| F5 | Spatial index, shptree.c read side: `SHPCreateTree`, `SHPTreeFindLikelyShapes`, `SHPDestroyTree`, disk-tree search. `SHPWriteTree` stays in C | Learner-developer | More practice on recursive public structs | With `SHAPELIB_RUST=ON`, these functions come from Rust, and new shptree tests pass in both builds | should | active |

## Non-goals

- Write support (`DBFWrite*`, `SHPWriteObject`, `SHPCreate*`, `SHPWriteTree`).
- sbnsearch.c and the contrib/ tools.
- A safe, idiomatic Rust crate for outside users, and a crates.io release.
- Upstream PRs to OSGeo/shapelib.
- Windows UTF-8 hooks (`SASetupUtf8Hooks`), and Windows or macOS builds of the Rust mode. The Rust mode is Linux only (CI runs on ubuntu-latest).
- Anti-goal: copying book text or exercise code into stories, code or write-ups.
- Anti-goal: a port that passes tests but that the owner didn't write and can't explain. The owner writes all implementation code.

## Constraints and risks

| Type | Description | Mitigation |
|---|---|---|
| technical | shapefil.h stays the public C API | Rust implements the existing signatures. cheadergen output only checks them |
| technical | C tests pass after every story, in both build modes | Two-build CI from F1 |
| technical | Rust shares the public structs with the C write code | bindgen'd structs plus layout tests. Rust never owns the handle layout |
| technical | Allocator mix: `SHPDestroyObject` also frees objects from C's `SHPCreateObject` | Rust allocates `SHPObject` and its arrays with libc `malloc`. This is the section 02 case |
| technical | The close functions write | Rust `SHPClose`/`DBFClose` call the C write functions through FFI |
| business | One person, part-time, 5 weeks as a hard stop, personal fork, no upstream PRs | F5 in Later. One PR per story. Now is planned so sections 01 to 10 finish inside 5 weeks, with section 11 last |
| compliance | Keep shapelib's LICENSE-MIT and LICENSE-LGPL | No change to the license files |
| compliance | The course is PolyForm-Noncommercial | Stories and write-ups link to book sections and exercise folders. They never copy text or exercise code |

## Assumptions

| Assumption | How to check it |
|---|---|
| The `shpdump` and `dbfdump` output covers enough behaviour to catch read-path regressions | Compare it with the `dbf_test` and `shp_test` coverage during F1 |
| The sample data in `tests/shape_eg_data` covers all shape types the port handles | List the shape types per file during F1 |

## Research

- Implementation repo state: commit 7e26d8b in github.com/tasarma/shapelib-rs. It has a workspace with `shapelib-core` and `shapelib-ffi`, lints, CI, Miri, cargo-deny, `docs/bench-c-baseline.txt` and `project_setup.md`.
- shapefil.h: `SHPInfo`, `DBFInfo`, `SHPObject`, `SAHooks` and `SHPTreeNode` are public structs.
- shpopen.c: `SHPClose` calls `SHPWriteHeader`. `SHPDestroyObject` frees with `free()` and returns early for fast-mode objects.
- dbfopen.c: `DBFClose` calls `DBFWriteHeader`, `DBFFlushRecord` and `DBFUpdateHeader`. The code writes header byte 0 as 0x03 and never reads it.
- tests/shp_bench.cc: one benchmark, `SHPOpen` plus `SHPReadObject` over every record.
- Course chapter 3 index: https://mainmatter.com/c-to-rust-migration-book/course/03_intermediate/00_readme. Exercises: https://github.com/mainmatter/migrating-c-to-rust/tree/main/exercises/03_intermediate (folders 01_rewrite_a_module to 11_benchmarking).

## Rejected or deferred ideas

| Idea | Verdict | Reason |
|---|---|---|
| shptree.c in the MVP (F5) | defer | Time budget. The owner chose to move it to Later |
| Approach B, side by side | reject | Weakens the incremental-migration evidence |
| Approach C, Rust-owned handles | reject | Forces a port of the write paths |

## Left to the builder

- Names of the split C files, and how CMake builds the Rust staticlib (custom command or Corrosion). PM call.
- bindgen output: checked in, with layout tests. PM call.
- The section-to-story mapping, as long as every section from 01 to 11 has at least one story. Section 08 is a "read only" story plus the unknown-value rule.
- F1 setup stories practise section 01 (module swap), 03 (debug build) or 04 (lints), so every story has a "Learn first". PM call.
- "Exercise solved" means the course exercise, done before the story. The solution stays in the owner's own copy of the course repo, never in shapelib-rs. Story points include the exercise time. PM call.
- Publishing a write-up to the website is outside the backlog. A story is done when its note is in the repo. PM call.
- No speed target. The Rust build may be slower than C if the section 11 write-up explains why. PM call.
- New sample files or tests join F1 only when a shape type is missing from `tests/shape_eg_data`. Other coverage gaps are written down, not fixed. PM call.
- The mattpocock skills (`tdd`, `diagnosing-bugs`, `pr`, `code-review`) are suggested tools in each story, not required steps. PM call.

## Open questions

- Hours per week are not given. The roadmap sizes Now to the 5-week hard stop and puts the section 11 benchmark last.
- The course shows no URL for each section. Until one is known, "Learn first" links the chapter index plus the exercise folder.

## Decision log

| Date | Decision | Reason | Decided by |
|---|---|---|---|
| 2026-12-12 | F5 shptree moves to Later | 5-week budget. A finished port beats an 80% one | owner |
| 2026-12-12 | 5 weeks is a hard stop | Owner's time budget | owner |
| 2026-12-12 | Approach A, swap the module in the build | Matches book section 01 and the "C tests pass after every story" rule | owner |
| 2026-12-12 | Core Idea approved, verdict narrowed | Owner reviewed the Core Idea and the PM calls | owner |
| 2026-12-12 | Planning docs live in docs/pm/ of the implementation repo, and sync goes to GitHub Issues in tasarma/shapelib-rs | Owner's choice in Stage 3 | owner |
