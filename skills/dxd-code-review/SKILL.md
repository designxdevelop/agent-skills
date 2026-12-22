---
name: dxd-code-review
description: >-
  Run a strict DXD structural code review focused on maintainability,
  abstraction boundaries, file sprawl, and branching complexity.
disable-model-invocation: true
---

# DXD Code Review

Run only when explicitly asked. Review the current branch—or the specific files, commits, or PR named by the user—without editing files unless asked; stop and report if there is no diff. Look for behavior-preserving structural changes that make the implementation smaller, simpler, and more inevitable rather than merely tidier.

## Structural blockers

Evaluate these before spending time on style or naming:

| Blocker | What it looks like | Cleaner direction |
| --- | --- | --- |
| Missed simplification | Preserves concepts, duplicate branches, helpers, or modes that could disappear. | Reframe the model or collapse branches so the simpler flow is obvious. |
| Spaghetti growth | Adds one-off conditionals, booleans, nullable modes, or special cases to busy paths. | Move behavior behind a focused abstraction, typed state model, policy, or pure helper. |
| File sprawl | A changed file crosses or approaches 1000 lines without a strong structural reason. | Split by ownership, feature boundary, or pure logic boundary before it hardens. |
| Wrong layer | Feature logic leaks into shared paths or bypasses the package that owns the concept. | Move logic to the canonical owner and reuse existing helpers. |
| Weak contracts | Casts, `any`, `unknown`, unnecessary optionality, or silent fallbacks hide invariants. | Make the boundary explicit with typed models, schemas, or narrower APIs. |
| Hollow abstraction | Wrappers, generic magic, or pass-through helpers add indirection without reducing complexity. | Delete the abstraction or replace it with a direct, boring flow. |
| Brittle orchestration | Serializes independent work or leaves related updates half-applied. | Parallelize or make updates atomic when it also simplifies reasoning. |

Do not settle for naming tweaks when the real issue is structural. Never recommend a broad rewrite without a smaller behavior-preserving restructuring path, and do not conflate performance micro-optimization with maintainability unless orchestration also becomes simpler.

## Output and approval bar

Be direct and demanding without being rude. Lead with fewer, high-conviction structural findings ordered by severity—each with `file:line`, design cost, and the concrete cleaner direction—and close with an explicit approval verdict.

Do not approve merely because behavior works. Treat any clear violation of the structural blockers above, or any missed obvious decomposition that would materially improve maintainability, as a presumptive blocker unless clearly justified.
