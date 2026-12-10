---
name: data-oriented-design
description: >-
  Redesign performance-critical data structures around how they are accessed:
  flat arrays with index handles instead of hash maps and pointers, struct-of-arrays
  layouts, bit-packed indices, inline-capacity lists, and bitsets, instead of
  adding caches. Use when asked to apply data-oriented design, or to make a
  profiled hot loop or data structure faster in systems code.
---

# Data-Oriented Design

Lay data out for the loops that read it. These are structural redesigns, not quick fixes. For cheap app-level wins such as sequential awaits or whole-row reads, use [hot-path-audit](../hot-path-audit/SKILL.md).

## When it pays

- A profile or benchmark puts time in loops over many elements (cache misses, allocation, or pointer chasing). Without one, write a benchmark first.
- The language controls memory layout (C, C++, Rust, Zig, Go, Swift value types, or typed arrays in JS/Wasm). In GC object graphs (most TypeScript, Python, Ruby) these moves rarely transfer—say so instead of forcing them.
- Skip cold code, I/O-bound paths, and tiny collections.

## Moves and non-obvious traps

1. **Hash tables → flat arrays:** Assign dense integer IDs internally and keep a hash map only at the boundary for external keys. Watch out for sparse/unbounded keys and remember deletions need a free list.
2. **Pointers → index handles:** Smaller indices survive reallocation and serialize directly. When slots are reused, use generational handles (`index + generation`) so stale handles fail loudly.
3. **Bit-packed indices:** Pack hot tags/flags/small lengths into spare upper bits to skip a memory load. Define the bit layout in one place behind helpers and assert the index stays within its bit budget.
4. **AoS → SoA (or hot/cold split):** Use SoA when hot loops read a few fields across many elements; keep structs when loops read most fields together. Decide from the loop, not taste.
5. **Inline-capacity lists** (`SmallVec`, `llvm::SmallVector`, `ArrayVec`/`std::inplace_vector`): Size inline capacity from measured distributions, keep the spill/overflow path intact, and verify the larger parent struct does not slow moves and copies.
6. **Bitsets over bool arrays:** 8× denser with popcount/ctz scans, but you lose per-element references and concurrent writes to adjacent bits require atomics.

## Caches

Caching patches over a slow design. Do not add caches; delete existing ones and make the underlying path fast instead. Exception: a cache in front of network, disk, or third-party I/O hides latency no layout change removes—report it rather than deleting it. Report before/after numbers for every removed cache.

## Execution & done criteria

- Measure a baseline on the real workload and keep only layout changes that measurably win.
- Keep public APIs stable at first when migrating many call sites incrementally.
- Pass the repository test suite before finishing (targeted tests are fine during intermediate coupled layout edits); leave commits and PRs to the user.
- Report old vs. new layouts, motivating loops, before/after benchmark numbers, caches removed or kept, and anything deliberately left alone.
