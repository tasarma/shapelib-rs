---
id: EPIC-005
title: Rust vs C read speed is measured and explained
status: draft
priority: 1
horizon: next
tracker_id: null
tracker_url: null
---

## Problem

**Traces to:** F4

The learner-developer needs a measured result for book section 11. Without numbers, the write-ups can't say what the port costs or gains. `shp_bench` exists, but it only runs against the C library, on 2.1 MB of sample data.

## Outcome

The same `shp_bench` runs against the C library and the Rust-backed library. The numbers for both are recorded, and the section 11 write-up explains them. This epic ends the 5 weeks.

## Scope

**In:**
- `shp_bench` builds against the C library and against the Rust-backed library.
- The numbers for both builds are recorded.
- A decision on the sample data: the 2.1 MB set or a larger public-domain file.
- The section 11 write-up explains the result.

**Out:**
- A speed target. The Rust build may be slower than C if the write-up explains why.
- New benchmarks other than `shp_bench`, for example for shptree or the DBF read path.
- Copying book text or exercise code.

## Prioritization

Value-effort, ranked by relative judgment. The owner accepted these inputs on 2026-12-12.

- **Value:** medium. It covers one book section and one success metric.
- **Effort:** small. `shp_bench` already exists.
- **Priority:** 1 of 5. The number follows the build order, so this epic comes last.

## Success metrics

- The `shp_bench` numbers for both builds are recorded.
- The section 11 write-up `docs/notes/US-NNN.md` records and explains the Rust-vs-C result for the SHP read path.

## Stories

| In-scope item | Stories |
|---|---|
| | |
