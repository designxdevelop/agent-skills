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

Lay data out for the loops that read it. These are redesigns, not quick fixes: each
changes a type that many call sites use. For cheap app-level wins such as sequential
awaits or whole-row reads, use [hot-path-audit](../hot-path-audit/SKILL.md).

## When it pays

- A profile or benchmark puts the time in loops over many elements: cache misses,
  allocation, or pointer chasing. With neither, write a benchmark first.
- The language controls memory layout: C, C++, Rust, Zig, Go, Swift value types, or
  typed arrays in JS and Wasm. In garbage-collected object graphs (most TypeScript,
  Python, Ruby) these moves rarely transfer; say so instead of forcing them.
- Skip cold code, I/O-bound paths, and structures with a few dozen elements.

## The moves and their traps

1. **Hash tables → flat arrays.** When you control the keys, assign dense integer IDs
   and index directly. Keep a hash map only at the boundary, to translate external
   keys (names, user IDs) once. Sparse or unbounded keys waste memory; deletions need
   a free list.
2. **Pointers → indices into the array.** 32-bit or smaller indices halve the size of
   64-bit pointers, survive reallocation, and serialize as-is. When slots are freed
   and reused, use generational handles (index plus generation) so stale handles fail
   loudly.
3. **Hot data in the index's upper bits.** Pack a type tag, flag, or small length
   into spare bits so the common check needs no memory load. Define the bit layout in
   one place, keep packing behind helpers, and assert the index stays inside its bit
   budget.
4. **Array of structs → struct of arrays** when hot loops read a few fields of many
   elements. Keep structs, or split hot and cold fields, when loops read most fields
   of each element together. Decide from the loop, not from taste.
5. **Heap lists → inline-capacity lists** (`SmallVec`, `llvm::SmallVector`, or
   fixed-capacity containers like `std::inplace_vector` / `ArrayVec` when a hard
   bound exists) when most lists are small. Choose the capacity from measured sizes,
   keep the spill or overflow path working, and check that the larger parent struct
   does not slow its own moves and copies.
6. **Array of bools → bitset** (`std::bitset`, `fixedbitset`, `std.bit_set`, a `u64`
   array). It is 8x smaller and scans with popcount and count-trailing-zeros. It
   loses per-element references, and concurrent writes to neighboring bits need
   atomics.

## Caches

Caching is a patch over a slow design. Do not add caches. Delete existing ones and
make the underlying path fast instead. A cache in front of the network, disk, or a
third-party API hides I/O that no layout change removes: report it rather than
deleting it. Give before and after numbers for every removed cache.

## Working

- Benchmark the real workload before and after each move. Keep only changes that win.
- Change one structure at a time. Keep its public API at first so call sites can move
  incrementally.
- Run the repository's tests after each move. Leave commits and pull requests to the
  user.

## Report

For each structure, give the old and new layout, the loops that motivated it,
benchmark numbers, caches removed or kept, and what was left alone and why.
