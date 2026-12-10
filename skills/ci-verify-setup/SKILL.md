---
name: ci-verify-setup
description: >-
  Set up one reliable project verification command and run it in CI. Use when
  local checks are scattered or missing, CI is absent or broken, or agents
  cannot consistently verify their changes.
---

# CI Verify Setup

Give coding agents one dependable local verification command and run that exact command in CI so local and remote feedback agree.

- **One local command:** Reuse an existing script if it covers the project's real checks; otherwise compose one named by local convention (`verify`, `check`, or equivalent) from existing scripts. Do not introduce a new package manager, lockfile, linter, formatter, or test framework just to make CI exist—if the repo has no runnable checks yet, ask which checks to add.
- **Exact CI mirror:** Configure CI to install dependencies from the repo's lockfile on the repo's supported runtime versions (matching the default branch) and invoke that single verification command rather than a separate duplicated checklist. Do not drop existing CI job coverage without stating what replaces it.
- **Document the command:** Record the verification command in the repo's contributor or agent docs, noting any checks intentionally excluded and why.
- **Done criteria:** The local verification command runs cleanly and workflow syntax is validated where possible; report pre-existing failures or environment blockers rather than weakening checks to get green.
