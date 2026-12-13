---
product: shapelib-rs
status: approved
updated: 2026-12-12
prioritization: value-effort
core_idea: docs/pm/core-idea.md
---

# Roadmap: shapelib-rs

> In 5 weeks, run the read paths of safileio.c, dbfopen.c and shpopen.c from Rust behind an unchanged shapefil.h, with every Mainmatter chapter 3 section practised in a story and written up.

Now/Next/Later shows commitment, not dates. **Now** is in progress or committed, **Next** is shaped and likely, **Later** is directional.

Ranking uses value-effort by relative judgment. No numeric scores were given.

## Now

**Why these are Now:** They test the riskiest assumption: a module can move from C to Rust behind shapefil.h while CI stays green in both builds. They also deliver the core value alone: one real C module served by Rust, with sections 01, 03 and 04 practised and written up. Value is high, effort is low to medium.

| Theme / epic | Core Idea features | Outcome | Persona | Why now |
|---|---|---|---|---|
| Safety net for every swap | F1 | CI builds and tests the C-only build and the Rust-backed build. The dump-diff test runs over all sample files | Learner-developer | Every later story depends on it. The file splits and the CMake changes are the biggest unknown |
| First module in Rust | F2 | Rust serves safileio.c through `SAHooks` | Learner-developer | 187 lines, and F3 and F4 use it. It proves the swap end to end on the smallest module |

## Next

**Why these are Next:** They start when F2 is merged. By then the swap, the bindgen'd structs and the two-build CI are proven. Both fit inside the 5 weeks. Value is high, effort is large.

| Theme / epic | Core Idea features | Outcome | Persona | Why not now | Open questions |
|---|---|---|---|---|---|
| DBF read path | F3 | Rust serves the DBF read functions. Sections 05, 06, 07 and 08 are practised | Learner-developer | Needs the F2 hooks and the F1 split of dbfopen.c | Does `DBFClose`, which calls C write code, need its own story? |
| SHP read path and benchmark | F4 | Rust serves the SHP read functions. Sections 02, 09, 10 and 11 are practised. Rust vs C numbers are recorded | Learner-developer | Needs the F2 hooks. Comes after F3, so the section 11 benchmark lands last | Is the 2.1 MB sample data enough for a useful benchmark, or does it need a larger public-domain file? |

F4 doesn't depend on F3. The owner's order stays: F3 puts the string and error-code basics in place, and the benchmark ends the 5 weeks.

## Later

**Why these are Later:** The 5-week hard stop leaves no room for F5. It is a bet on one more write-up, not part of the core value.

| Theme | Core Idea features | Bet / hypothesis | Signal we're waiting for |
|---|---|---|---|
| Spatial index | F5 | Recursive public structs (`SHPTreeNode`) are worth one more write-up | F4 is done before the 5 weeks end, or the owner continues past them |

## Not doing

- Write support (`DBFWrite*`, `SHPWriteObject`, `SHPCreate*`, `SHPWriteTree`): non-goal.
- sbnsearch.c and the contrib/ tools: non-goal.
- A safe, idiomatic Rust crate for outside users, and a crates.io release: non-goal.
- Upstream PRs to OSGeo/shapelib: non-goal.
- Windows UTF-8 hooks, and Windows or macOS builds of the Rust mode: non-goal.

## Coverage

| Feature | Horizon |
|---|---|
| F1 | Now |
| F2 | Now |
| F3 | Next |
| F4 | Next |
| F5 | Later |

## Constraints considered

- shapefil.h stays the public C API: no feature changes it.
- The C tests pass after every story, in both builds: F1 adds this check before any port.
- Read paths only: F2 to F5 port read functions only. Write functions stay in C.
- The Rust-backed build is Linux only: CI runs on ubuntu-latest.
- Personal fork, one person, part-time, 5 weeks as a hard stop: Now and Next fit inside it. F5 sits outside it.
- Keep LICENSE-MIT and LICENSE-LGPL: no feature touches them.
- The course is PolyForm-Noncommercial: stories link to book sections and exercise folders, and never copy them.
