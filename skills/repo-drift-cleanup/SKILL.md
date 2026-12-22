---
name: repo-drift-cleanup
description: >-
  Prune drifted agent docs (AGENTS.md, CLAUDE.md, rules, skills) by replacing
  enforceable rules with lints, types, and tests, with optional blinded
  ablation.
---

# Repo Drift Cleanup

Unstructured agent prose drifts silently and taxes every context window. Replace mechanically enforceable rules with executable checks, delete dead or restated text, and retain only concise, non-default judgment calls. Honor audit-only requests without editing files.

## Inventory and classify

Locate tracked agent-facing text in scope (`git ls-files`: root instruction files, editor rules, repo-local skills, and agent-facing architecture/spec/contributing docs). Skip vendored/generated files, legal files, and end-user docs unless explicitly included.

Record byte counts per file and total, then classify every rule or claim:

| Bucket | Criterion | Action |
| --- | --- | --- |
| **Restates code or types** | Duplicates signatures, directory trees, schemas, config, or rules already enforced by CI | Delete |
| **Mechanically enforceable** | Can be checked by a linter, typechecker, typed API, build check, or test | Enforce first, then delete prose |
| **Irreducible judgment call** | Taste, trade-offs, external process, or invariants code cannot check | Keep only if concise and non-default |

## Enforce first, then prune

1. **Enforce first:** Move enforceable rules into the repo's existing linter, typechecker, typed API, CI script, or test suite—reuse the existing toolchain rather than adding a heavy framework for a single rule, and verify each new check fails on a violation and passes clean.
2. **Delete dead prose:** Remove claims that restated code/types or are now mechanically enforced.
3. **Trim surviving instructions:** Keep only concise judgment calls automated checks cannot catch.

## Optional empirical ablation

Read [references/ablation-eval.md](references/ablation-eval.md) only when the user explicitly asks to benchmark whether surviving instructions justify their context cost. Never fabricate scores when isolated replicates or an independent judge are unavailable.

Report before/after byte counts, enforcement added, prose deleted, and the judgment calls retained.
