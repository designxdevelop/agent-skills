---
name: repo-drift-cleanup
description: >-
  Audit unstructured agent-facing repo text (AGENTS.md, CLAUDE.md, editor rules,
  skills, architecture and spec docs), replace enforceable rules with code,
  types, lints, and tests, and prune dead or restated prose. Optionally runs a
  blinded ablation eval when empirical proof of surviving text is requested.
  Use when trimming bloated agent docs or cleaning up drifted repo instructions.
---

# Repo Drift Cleanup

Unstructured agent prose drifts silently and taxes every context window. Replace everything mechanically enforceable with executable checks, delete dead or restated text, and keep only concise irreducible judgment calls.

Honor narrower user scope: if asked for an audit only, stop after the inventory without editing files. For session-history instruction tuning rather than a repo-wide prose audit, use [learn](../learn/SKILL.md).

## Inventory and classify

Find every tracked agent-facing text file in scope via `git ls-files`: root instructions (`AGENTS.md`, `CLAUDE.md`, `.github/copilot-instructions.md`), editor rules (`.cursor/rules/*`, etc.), repo-local skills (`skills/`, `.agents/skills/`, `.claude/skills/`, `.codex/skills/`), and architecture, spec, or contributing docs meant to guide changes. Skip vendored/generated files, legal files (`LICENSE`, `PRIVACY.md`), and public end-user docs unless explicitly included.

Record byte counts by file and total, then classify each rule or claim:

| Bucket | Criterion | Action |
| --- | --- | --- |
| **Restates code or types** | Duplicates signatures, directory trees, schemas, config, or rules already enforced by CI | Delete |
| **Mechanically enforceable** | Can be checked by a linter, compiler/type check, typed API, build check, or test | Enforce first, then delete prose |
| **Irreducible judgment call** | Taste, trade-offs, external process, or invariants code cannot check | Keep only if concise and genuinely non-default |

## Enforce first, then prune

Work in order so coverage never drops while prose disappears:

1. **Enforce first:** Move mechanically enforceable rules into the repo's existing linter, typechecker, typed API, CI script, or test suite. Reuse the existing toolchain rather than adding a heavy framework for a single rule, and verify each new check fails on a violation and passes on the clean repo.
2. **Delete dead prose:** Remove claims that restated code/types or are now enforced in code/CI.
3. **Trim root instructions:** Keep only concise judgment calls automated checks cannot catch.

## Optional empirical ablation

If the user explicitly asks to empirically benchmark whether surviving instructions/skills earn their context window, read [references/ablation-eval.md](references/ablation-eval.md) for the blinded ablation protocol. Never fabricate scores when the environment cannot run isolated replicates or an independent judge.

## Verify and report

Run the repo's full verification suite after finishing edits, and leave commits, pushes, and PRs to the user unless asked. Report before/after byte counts, enforcement added, prose deleted, and the concise judgment calls retained.
