---
name: hot-path-audit
description: >-
  Scan a codebase's hot paths for cheap, reviewable performance wins: sequential
  awaits that could run concurrently, whole-row database reads, redundant URL
  parsing, regexes rebuilt per call, and single-key reads from large JSON columns.
  Use when asked for a hot-path audit, a perf sweep, or to find these patterns
  across one or more repositories.
---

# Hot-Path Audit

Five patterns that produce small, easy-to-review diffs and real latency or load wins.
Credit: Dylan Garcia ([1](https://x.com/_dylanga/status/2117099613022732412),
[2](https://x.com/_dylanga/status/2117400205314421058)).

## Scope

Hot paths are request handlers, API routes, Workers, queue consumers, render paths,
loops over data, and utilities those call often. Skip one-off scripts, tests, seeds,
migrations, generated or vendored code, and build output. A repository that reports
thousands of source files is usually vendored or generated; find the app code with
`git ls-files` first.

Data-layout redesigns such as flat arrays, struct-of-arrays, and bitsets are out of
scope; use [data-oriented-design](../data-oriented-design/SKILL.md).

## The checks and their traps

1. **Sequential independent async calls** → `Promise.all`, `async let`, or a task group.
   Parallelize only calls with no data, ordering, or side-effect dependency (a write
   followed by a read of the same record is dependent). It gains nothing inside a
   single-connection transaction. Respect rate-limited APIs. On D1, use `db.batch()`.
2. **Loading a whole row to read a few fields** → select only the needed columns
   (`SELECT *`, bare `.select()`, ORM finds without `columns`/`select`, Supabase
   `.select('*')`). First confirm nothing downstream needs the rest: responses sent
   to clients, spreads, caches, or functions that read more fields.
3. **Unnecessary `new URL()`** → drop re-parses of the same string, parses used only
   to concatenate or compare, and parses inside loops. Keep parses that validate
   untrusted input at a trust boundary.
4. **Regexes built inside functions or loops** → hoist to module scope. Prioritize
   dynamic `new RegExp(...)` in loops, regexes in hot handlers, and Swift
   `NSRegularExpression`/`Regex` construction. Never share a `/g` or `/y` regex used
   with `.test()` or `.exec()` without resetting `lastIndex`. Hoisting a literal in a
   cold function is noise; Python's `re` already caches patterns.
5. **Hot-path reads of one key from a large JSON/jsonb column** → recommend promoting
   that key to a real column. Large jsonb values are TOASTed, so reading one key can
   detoast far more data than it returns. The SQLite/D1 equivalents are
   `json_extract` or parsing a JSON text column to read one field. Report only: the
   change needs a migration and a backfill.

## Working

- For multi-repo sweeps, fetch first (`git fetch`)—do not pull or edit checkouts that
  have uncommitted work or a feature branch checked out. Create a worktree from the
  default branch, for example
  `git worktree add ../.perf-worktrees/<repo> -b perf/hot-path-audit origin/HEAD`.
- When auditing many repositories, give each subagent the checks and traps above.
  Have each finding return `file:line`, the check number, why the code is hot, the
  proposed diff, and its risk.
- When asked to apply fixes (not report-only), make only high-confidence,
  behavior-preserving changes, run the repository's typecheck and tests, and leave
  commits, pushes, and pull requests to the user.

## Report

For each repository, list what was fixed, what was recommended but not applied and
why, what was skipped and why, plus the branch or worktree (if used) and verification
result.
