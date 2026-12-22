# Profiled data-layout redesign (Data-Oriented Design)

Read this only when a profile or benchmark shows significant time in hot loops over many elements (cache misses, allocations, or pointer chasing).

## Preconditions

- **Benchmark first:** Require a baseline on the real workload before restructuring, and keep only changes that measurably win.
- **Layout control:** Applies where the language controls memory layout (C, C++, Rust, Zig, Go, Swift value types, or JS/Wasm typed arrays). In GC object graphs (most TypeScript, Python, Ruby), these moves rarely transfer—say so instead of forcing them.
- Skip cold code, I/O-bound paths, and tiny collections.

## Moves and non-obvious traps

1. **Hash tables → flat arrays:** Use dense integer IDs internally and keep a hash map only at external boundaries. Guard against sparse/unbounded keys, and maintain a free list for deletions.
2. **Pointers → index handles:** Smaller indices survive reallocation and serialize cleanly. When slots can be reused, use generational handles (`index + generation`) so stale handles fail loudly.
3. **Bit-packed indices:** Pack hot tags, flags, or small lengths into unused upper bits to avoid an extra load. Centralize bit layout behind helpers and assert the index stays within its bit budget.
4. **AoS → SoA (or hot/cold split):** Use SoA when hot loops touch a few fields across many elements; keep structs when loops read most fields together.
5. **Inline-capacity lists** (`SmallVec`, `llvm::SmallVector`, `ArrayVec`/`std::inplace_vector`): Size inline capacity from measured distributions, keep the heap spill path intact, and verify the larger parent struct does not regress moves or copies.
6. **Bitsets over bool arrays:** 8× denser with popcount/ctz scans, but you lose per-element references and concurrent writes to adjacent bits require atomics.

## Caches

Do not add caches to mask slow data layouts; remove internal computation caches once the underlying layout is fast, reporting before/after benchmarks for each removal. **Exception:** keep caches in front of network, disk, or third-party I/O (report them rather than deleting them).

Keep public APIs stable during incremental migrations across many call sites, and report old vs. new layouts, motivating loops, and before/after numbers.
