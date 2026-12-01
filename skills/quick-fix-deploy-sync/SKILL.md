---
name: quick-fix-deploy-sync
description: >-
  Sync production and staging Git branches with fast-forward merges and push.
  Use for hotfix promotion, backports to staging, or keeping release branches
  aligned after or alongside a fix commit.
---

# Quick Fix Deploy Sync

Keep production and staging branches aligned using fast-forward-only merges (`--ff-only`)—no merge commits, no silent rebases, and no force-pushing.

## 1. Resolve branch names

Discover the production and staging branch names before any git writes, in order:

1. Project docs: `AGENTS.md`, `README.md`, `docs/setup.md`, `.github/workflows/*`
2. Remote default branch: `git symbolic-ref --short refs/remotes/origin/HEAD` (fallback: `git remote show origin`)
3. Common defaults: production (`main`, `master`) and staging (`dev`, `staging`, `develop`, `preview`)

If still ambiguous, ask once which branch is production and which is staging.

## 2. Preflight

Record the starting branch (`git branch --show-current`) and fetch before inspecting refs:

```bash
git fetch origin
git status
git branch -vv
```

Handle uncommitted work first:
- If the user asked to commit a fix and sync both branches, stage only the fix files, commit, and push that branch before comparing tips.
- Otherwise, if the working tree is dirty, stop and report instead of committing or stashing unasked.

Compare both remote tips (and check for unpushed local commits on either branch):

```bash
git rev-parse origin/<production> origin/<staging>
git log --oneline origin/<staging>..origin/<production>
git log --oneline origin/<production>..origin/<staging>
```

Stop and report if either branch is missing on `origin`, or if the branches have diverged (see step 5). If a branch exists on `origin` but not locally, create a local tracking branch when checking it out.

## 3. Choose direction

- **Backport** (fix on production; staging should match): fast-forward `<staging>` to `<production>`.
- **Promote** (fix verified on staging; ready to ship): fast-forward `<production>` to `<staging>`.
- **Keep in sync**: fast-forward the lagging branch to the leading branch (the side ahead after `git fetch`).
- **Already equal** (and no unpushed local commits): report already synced—no push needed.

## 4. Fast-forward sync and verify

Push the `<leading>` branch first if it has unpushed local commits, then fast-forward `<lagging>` to `origin/<leading>`:

```bash
git checkout <lagging>
git pull --ff-only origin <lagging>
git merge --ff-only origin/<leading>
git push origin <lagging>
git checkout <starting-branch>
```

Stay on `<lagging>` or `<leading>` only if the user asked to. Never use plain `git merge`, `git pull` without `--ff-only`, `git rebase`, `git commit --amend` on pushed commits, or `git push --force` without explicit user approval.

If `git push` is rejected by branch protection or required PR rules, stop and report the rejection (suggest opening a PR if required)—never bypass protections or force-push.

Verify both remote tips match:

```bash
git rev-parse origin/<production> origin/<staging>
git log -1 --oneline --decorate origin/<production> origin/<staging>
```

Report both branch names and SHAs, sync direction, push status, current branch, and any relevant CI/deploy hooks (do not trigger a deploy unless asked).

## 5. Diverged branches

If branches have diverged or `git merge --ff-only` fails, stop and show both sides:

```bash
git log --oneline --left-right origin/<production>...origin/<staging>
```

Present concrete options—open a merge PR, rebase `<staging>` onto `<production>` (needs approval), or reset `<staging>` to `<production>` (destructive; needs approval)—and wait for the user to choose.
