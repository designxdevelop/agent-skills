---
name: quick-fix-deploy-sync
description: >-
  Sync production and staging Git branches with fast-forward-only merges and
  push for hotfix promotion, backports, or release branch alignment.
---

# Quick Fix Deploy Sync

Keep production and staging branches aligned using fast-forward-only merges (`--ff-only`)—no merge commits, no silent rebases, and no force-pushes.

## Resolve branches and direction

- Resolve production and staging branch names from repo docs/workflows (`AGENTS.md`, `README.md`, `.github/workflows/*`), `origin/HEAD`, or standard defaults (`main`/`master` and `staging`/`dev`/`develop`/`preview`). Ask once if ambiguous.
- Direction:
  - **Backport (`staging ← production`):** fast-forward staging to production.
  - **Promote (`production ← staging`):** fast-forward production to staging.
  - **Keep in sync:** fast-forward whichever remote tip lags behind the other; if already equal with no unpushed commits, report already synced and stop.

## Stop conditions

- **Dirty tree:** If asked to commit a fix and sync, stage and commit only the fix files first and push that branch. Otherwise stop and report a dirty tree—never stash or commit unasked.
- **Fast-forward only:** Never use plain `git merge`, `git pull` without `--ff-only`, `git rebase`, `git commit --amend` on pushed commits, or `git push --force` without explicit approval.
- **Branch protection:** If a push is rejected by branch protection or required-PR rules, stop and suggest a PR—never bypass protections.
- **Diverged tips:** If tips diverge or `--ff-only` fails, stop, show `git log --oneline --left-right origin/<production>...origin/<staging>`, present concrete options (merge PR, approved rebase, or approved reset), and wait for the user to choose.
- **Starting branch:** Return to the starting branch when finished unless asked to stay. Report final branch names, SHAs, sync direction, and push status without triggering deploys unless asked.
