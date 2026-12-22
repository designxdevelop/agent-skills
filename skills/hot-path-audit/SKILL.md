---
name: hot-path-audit
description: >-
  Audit hot paths for performance wins—sequential awaits, whole-row reads,
  redundant URL/regex work, large JSON reads, or profiled data-layout redesigns.
---

# Hot-Path Audit

Five application-level patterns that yield small, reviewable diffs and real latency or load reductions. Credit: Dylan Garcia ([1](https://x.com/_dylanga/status/2117099613022732412), [2](https://x.com/_dylanga/status/2117400205314421058)).

For CPU- or memory-bound loops in layout-controlled languages backed by a profile or benchmark, read [references/data-layout.md](references/data-layout.md) instead of applying app-level checks.

## Scope

Inspect hot paths: request handlers, API routes, Workers, queue consumers, render paths, tight data loops, and utilities they call frequently. Skip one-off scripts, tests, seeds, migrations, generated or vendored code, and build output (check `git ls-files` if a repo reports thousands of files).

## Checks and non-obvious traps

1. **Sequential independent async calls** → `Promise.all`, `async let`, task group, or `db.batch()` on D1. Parallelize only calls without data, ordering, or write-then-read dependencies. Skip calls inside a single-connection transaction (they serialize anyway) and respect rate-limited APIs.
2. **Whole-row reads (`SELECT *`, bare `.select()`, unprojected ORM finds)** → select only needed columns after confirming no downstream client response, object spread, cache, or helper reads the rest.
3. **Redundant `new URL()`** → drop re-parses of the same string, parses used only for concatenation or comparison, and parses inside loops. Keep parses that validate untrusted input at a trust boundary.
4. **Regexes built per call or inside loops** → hoist to module scope, prioritizing dynamic `new RegExp(...)`, hot handlers, and Swift `NSRegularExpression`/`Regex`. Never share a `/g` or `/y` regex used with `.test()` or `.exec()` without resetting `lastIndex`. Skip cold literals and Python `re` (already cached).
5. **Single-key reads from large JSON/jsonb columns** → large Postgres `jsonb` values are TOASTed, so reading one key can detoast far more data than it returns (and SQLite/D1 `json_extract` or parsing JSON text pays full-value parse cost). **Report only**—promoting a key to a real column requires a migration and backfill.

## Boundaries

- For multi-repo sweeps, fetch first and work in an isolated branch or worktree from the default branch rather than editing dirty checkouts or active feature branches.
- Honor audit-only requests without editing files. When applying fixes, make only high-confidence, behavior-preserving edits and report what was fixed vs. recommended or skipped and why.
