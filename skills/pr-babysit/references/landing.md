# Landing safeguards

Read this only when merging or landing a PR is explicitly authorized.

## Pre-merge verification

Re-read live state immediately before merging: open PR, expected base and head SHA, actual required checks and branch-protection rules (never a hand-maintained check list), review requirements, unresolved actionable feedback, and mergeability. Passing evidence must apply to the current head SHA. Stop on missing or indeterminate evidence, GitHub errors, or timeouts; confirm no checks are required before treating an empty check set as green.

## Merge execution

- Bind the merge to the inspected head where supported (for example `gh pr merge --match-head-commit <sha>`). If the head changes, refresh and reassess.
- Use normal platform merge protections; never pass `--admin` or bypass branch protection as a timeout fallback.
- Arm auto-merge only when authorized, and report it as armed rather than merged.
- Verify the resulting merge state and commit. Report deployment separately—a merge does not prove deployment succeeded.

## Stacked PRs

Before merging a parent PR, inventory each child's head and base and plan how children retain their changes against the resulting base (especially after a squash merge). Never delete a branch still used as another open PR's base. After the parent lands, retarget and rebase/integrate each child without dropping review fixes, verify its diff and fresh checks, and continue watching authorized children against their updated heads.
