---
name: dxd-code-review
description: >-
  Review branch changes with a strict focus on maintainability, abstraction
  boundaries, file size, and branching complexity. Use when the user requests
  a DXD code review or an unusually deep structural critique.
disable-model-invocation: true
---

# DXD Code Review

Run only when explicitly asked. Review the current branch—or the specific files, commits, or PR named by the user—without editing files unless asked; stop and report if there is no diff. Be ambitious about structure: look for behavior-preserving changes that make the implementation smaller, simpler, and more inevitable rather than merely tidier.

## Review Lens

Evaluate these structural blockers before spending time on style or naming:

| Blocker | What It Looks Like | Cleaner Direction |
| --- | --- | --- |
| Missed simplification | The diff preserves concepts, duplicate branches, helpers, or modes that could disappear. | Reframe the model or collapse branches so the simpler flow becomes obvious. |
| Spaghetti growth | New one-off conditionals, booleans, nullable modes, or special cases land in busy paths. | Move behavior behind a focused abstraction, typed state model, policy, or pure helper. |
| File sprawl | A changed file crosses or approaches 1000 lines without a strong structural reason. | Split by ownership, feature boundary, or pure logic boundary before it hardens. |
| Wrong layer | Feature logic leaks into shared paths or the package that owns the concept is bypassed. | Move logic to the canonical owner and reuse existing helpers. |
| Weak contracts | Casts, `any`, `unknown`, unnecessary optionality, or silent fallbacks hide invariants. | Make the boundary explicit with typed models, schemas, or narrower APIs. |
| Hollow abstraction | Wrappers, generic magic, or pass-through helpers add indirection without reducing complexity. | Delete the abstraction or replace it with a direct, boring flow. |
| Brittle orchestration | Independent work is serialized or related updates can be left half-applied. | Parallelize or make updates atomic when it also makes the code easier to reason about. |

Do not settle for "rename this" feedback when the real issue is structural. Never recommend a broad rewrite without explaining the smaller behavior-preserving restructuring path, and do not conflate performance micro-optimization with maintainability unless orchestration also becomes simpler.

## Tone & Output

Be direct, serious, and demanding without being rude—for example:
- `this pushes the file past 1k lines. can we decompose this first?`
- `this works, but it makes the surrounding code more spaghetti. let's keep the behavior and restructure it.`
- `this refactor moves complexity around without deleting it. is there a simpler model?`

Lead with fewer, high-conviction structural findings ordered by severity. Give `file:line`, the design cost, and the concrete cleaner direction for each. Close with an explicit approval verdict.

## Approval Bar

Do not approve merely because behavior works. Treat any clear violation of the `Review Lens` blockers—or any missed obvious decomposition that would materially improve maintainability—as a presumptive blocker unless clearly justified.
