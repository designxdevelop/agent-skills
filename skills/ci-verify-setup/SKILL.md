---
name: ci-verify-setup
description: >-
  Set up one reliable project verification command and run it in CI. Use when
  local checks are scattered or missing, CI is absent or broken, or agents
  cannot consistently verify their changes.
---

# CI Verify Setup

Give coding agents one dependable local verification command and mirror that exact command in CI so local and remote feedback agree.

1. **Inspect existing setup**: check the package manager, lockfile, supported runtimes, scripts, current CI config, and contributor/agent docs to see what tests, linting, typechecking, formatting, and builds already exist.
2. **Define one local verification command**: reuse an existing command if it already covers the important checks; otherwise add one named by local convention (`verify`, `check`, or the repo's established equivalent) composed from existing scripts. Do not introduce a new package manager, lockfile, linter, formatter, or test framework just to make CI exist—if the repo has no runnable checks yet, ask the user which checks to add.
3. **Keep CI aligned**: configure CI to install dependencies using the repo's lockfile and supported runtime versions (matching the default branch) and run the exact same local verification command rather than a separate checklist. Never delete existing CI jobs without stating what replaces their coverage.
4. **Document the path**: record the exact verification command in README, contributing docs, or agent instructions, including any checks intentionally excluded and why.
5. **Verify honestly**: run the local verification command and validate workflow syntax where possible. Never weaken tests, suppress type errors, or skip checks to make CI pass; report pre-existing failures or environment blockers clearly.
