# Blinded ablation eval

Read this only when the user asks to empirically prove whether surviving instructions, rules, or skills improve output enough to justify their context cost. If the environment cannot run isolated replicates or a separate judge model, report the blocker and stop rather than fabricating scores.

## Validity requirements

- **Representative real tasks:** Pick real bug fixes, features, or refactors from the repo that exercise the surviving conventions, paired with an objective rubric and external automated probe tests held outside the repo under test so executors cannot inspect or overfit to them.
- **Pre-registered prune rule:** Record the tasks, rubric, and decision threshold before running any replicate, and do not revise them after seeing results.
- **Clean condition commits:** Build condition commits on top of the enforced baseline that differ **only** in the agent-facing text under test (identical code, types, lints, tests, and dependencies)—for example full text vs. domain judgment calls only vs. minimal root.
- **Isolated replicates:** Run fresh contexts in clean isolated checkouts/worktrees, sizing replicate count to stakes and token budget. Hold ambient global config constant across conditions and note it in the report.
- **Leak audit:** Record which instruction files were actually read vs. injected vs. untouched. Invalidate and re-run any replicate that leaks across conditions (reading other branches, eval scripts, or probe tests).
- **Blind grading:** Export only diffs and built artifacts with branch names, SHAs, paths, condition labels, commit messages, and agent notes stripped behind randomized blind IDs. Grade with both the external probe tests and a separate judge model in a fresh session.

## Apply findings

- Report per-condition medians and spreads for judge and probe scores, files never opened across replicates, and concrete examples where extra text helped or hurt.
- Apply the pre-registered prune rule without rationalizing losing text.
- Convert any failure mode that repeated across replicates into a lint rule, type constraint, or test—never into new prose.
- Remove temporary ablation worktrees and branches before final verification.
