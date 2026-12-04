---
name: repo-drift-cleanup
description: >-
  Audit unstructured agent-facing repo text (AGENTS.md, CLAUDE.md, editor rules,
  skills, architecture and spec docs), replace enforceable rules with code,
  types, lints, and tests, then run a blinded ablation eval to prune remaining
  prose that does not earn its context window. Use when trimming bloated agent
  docs, cleaning up drifted repo instructions, or proving which instructions
  and skills actually improve output.
---

# Repo Drift Cleanup

Unstructured agent prose drifts silently and taxes every context window. Replace
everything mechanically enforceable with executable checks, then prove empirically
which remaining instructions earn their keep.

Honor narrower user scope: if asked for an audit only, stop after Step 1 without
editing files. For session-history instruction tuning rather than a repo-wide
prose audit, use [learn](../learn/SKILL.md).

## 1. Inventory and classify

Use `git ls-files` to find every tracked agent-facing text file in scope: root
instructions (`AGENTS.md`, `CLAUDE.md`, `.github/copilot-instructions.md`),
editor rules (`.cursor/rules/*`, `.cursorrules`, `.windsurfrules`), repo-local
skills (`skills/`, `.agents/skills/`, `.claude/skills/`, `.codex/skills/`), and
architecture, spec, or contributing Markdown docs meant to guide changes. Skip
vendored/generated files, legal files (`LICENSE`, `PRIVACY.md`), and public
end-user docs unless explicitly included.

Record each file's path and byte size (plus total bytes), then break its claims
into discrete rules and classify every claim:

| Bucket | Criterion | Action |
| --- | --- | --- |
| **Restates code or types** | Duplicates signatures, directory trees, schemas, config, or rules already enforced by CI | Delete |
| **Mechanically enforceable** | Can be checked by a linter, compiler/type check, typed API, build check, or test | Enforce first, then delete prose |
| **Irreducible judgment call** | Taste, trade-offs, external process, or invariants code cannot check | Candidate to keep only if concise and proven in Step 3 |

## 2. Prune and enforce

Work in order so coverage never drops while prose disappears:

1. **Enforce first**: move mechanically enforceable rules into the repo's
   existing linter, typechecker, typed API, CI script, or test suite. Reuse the
   existing toolchain; do not add a heavy new framework for a single rule. Verify
   each new check fails on a violation and passes on the clean repo.
2. **Delete dead prose**: remove every claim that restated code/types or is now
   enforced in code/CI.
3. **Shrink root instructions**: trim root instruction files to only the concise
   irreducible judgment calls automated checks cannot catch.
4. **Checkpoint**: verify the repo's full test/lint/build suite passes on this
   enforced baseline before designing the ablation.

## 3. Blinded ablation eval

Before keeping any remaining instructions, rules, or skills, prove they improve
real work. If the environment cannot run isolated replicates or a separate judge
model, state the blocker explicitly and stop before making empirical claims—never
fabricate scores.

1. **Pick 1–2 representative real tasks** from the repo (real bug fixes,
   features, or refactors that exercise the surviving conventions) with:
   - An **objective rubric** with explicit point allocations.
   - **Automated probe/stress tests** held outside the repo under test so
     executors cannot inspect or overfit to them.
2. **Pre-register the prune rule** before running any replicate (for example:
   *drop the larger text set unless its median rubric score beats the smaller set
   by at least 2 points with no probe-test regression*). Record the tasks,
   rubric, and prune rule up front and do not revise them after seeing results.
3. **Build three clean condition commits** on top of the Step 2 enforced
   baseline that differ **only** in the agent-facing text under test (identical
   code, types, lints, tests, and dependencies):
   - **A (Full)**: all current/remaining instructions, rules, skills, and docs.
   - **B (Domain-only)**: concise domain/architecture judgment calls only.
   - **C (Minimal root)**: minimal root instructions only (0 skills, 0 extra
     docs or rules).
4. **Run 3 fresh isolated replicates per condition** (9 runs per task):
   - Fresh context and clean isolated checkout or `git worktree` per replicate.
   - Hold any unavoidable ambient user/global config constant across A, B, and C
     and note it in the report.
5. **Audit transcripts for reads and leaks**:
   - Record which files were actually opened/read vs. injected into the system
     prompt vs. never touched.
   - Invalidate and re-run any replicate that leaks across conditions (reading
     other branches/commits, eval scripts, or probe tests).
6. **Blind and grade**:
   - Export only each replicate's diff and built artifacts; strip branch names,
     commit SHAs, worktree paths, condition labels, commit messages, and agent
     notes.
   - Assign randomized blind IDs and keep the mapping sealed until grading ends.
   - Grade every blinded package with both the **automated probe tests** and a
     **separate judge model** (distinct from the executor, in a fresh session
     with only the task prompt, rubric, and blinded diff/artifacts).

## 4. Report, prune, and harden

1. **Report the scorecard**:
   - Before/after byte counts by file and total.
   - Enforcement added (lints, types, checks, tests) and prose deleted in Step 2.
   - Unblinded per-condition medians and replicate spreads for both judge scores
     and automated probe tests.
   - Docs, rules, and skills **never opened** across all replicates.
   - Concrete examples of where extra text helped and where it hurt (noise,
     over-engineering, conflicting directives).
2. **Apply the pre-registered prune rule**: delete every doc, rule, skill, or
   instruction block that fails the threshold. Do not rationalize keeping losing
   text.
3. **Harden recurring failure modes in code**: convert any mistake that repeated
   across replicates into a lint rule, type constraint, or test—never into new
   prose.
4. **Clean up and verify**: remove temporary ablation worktrees/branches, run
   the repo's full verification suite, and leave commits, pushes, and pull
   requests to the user unless asked.
