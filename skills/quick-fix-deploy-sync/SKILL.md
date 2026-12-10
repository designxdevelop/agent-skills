---
name: quick-fix-deploy-sync
description: >-
  Sync production and staging Git branches with fast-forward merges and push.
  Use for hotfix promotion, backports to staging, or keeping release branches
  aligned after or alongside a fix commit.
---

# Quick Fix Deploy Sync

Keep production and staging branches aligned using fast-forward-only merges (`--ff-only`)—no merge commits, no silent rebases, and no force-pushes.

## Resolve branches & direction

- Identify the production and staging branches from repo docs/workflows (`AGENTS.md`, `README.md`, `.github/workflows/*`), `origin/HEAD`, or standard defaults (`main`/`master` and `staging`/`dev`/`develop`/`preview`). Ask once if ambiguous.
- Sync direction: **backport** fast-forwards staging to production; **promote** fast-forwards production to staging; **keep in sync** fast-forwards the lagging remote tip to the leading tip. If already equal with no unpushed commits, report already synced and stop.

## Safety invariants

- **Dirty tree:** If the user asked to commit a fix and sync, stage and commit only the fix files first and push that branch. Otherwise, stop and report a dirty tree instead of stashing or committing unasked.
- **Fast-forward only:** Never use plain `git merge`, `git pull` without `--ff-only`, `git rebase`, `git commit --amend` on pushed commits, or `git push --force` without explicit user approval.
- **Branch protection:** If push is rejected by branch protection or required-PR rules, stop and report (suggesting a PR)—never bypass protections.
- **Diverged branches:** If tips have diverged or `--ff-only` fails, stop, show both sides (`git log --oneline --left-right origin/<production>...origin/<staging>`), present concrete options (merge PR, approved rebase, or approved destructive reset), and wait for the user to choose.
- **Restore starting branch:** Return to the user's starting branch when done unless they asked to stay on the synced branch.

## Report

State both branch names and final SHAs, sync direction, push status, current branch, and any relevant CI/deploy hooks (without triggering a deploy unless asked).
