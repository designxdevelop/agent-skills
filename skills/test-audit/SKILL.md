---
name: test-audit
description: >-
  Audit and simplify test suites around focused E2Es and API/database
  contracts, pruning redundant unit and component tests.
---

# Test Audit

Prefer a small suite of focused E2Es and real contract tests that proves the product works. Optimize for confidence and maintenance burden across the suite rather than the count of individually defensible tests. Keep scope tied to the user's task; an ordinary edit is not a repo-wide audit.

## Strongest useful boundary

- **Focused E2Es own user-visible behavior:** Critical journeys, navigation, forms, approval flows, and downloads—one clear outcome per test through the real app, avoiding giant all-purpose journeys or setup-heavy repeats for minor variations.
- **API/database integration tests own server contracts:** Authorization, persistence, accounting, idempotency, and failure recovery against real local storage where practical.
- **Unit tests are selective exceptions:** Complex parsing, algorithms, serialization, or consequential edge cases hard to exercise reliably at a stronger boundary. Require a concrete reason for isolation.
- **Simple component and helper tests are first to prune:** Rendering, labels, ordinary callbacks, navigation wiring, trivial transforms, and private call shapes rarely need separate tests once a focused journey covers them.

Do not recreate every deleted unit test as an E2E—pick representative journeys and put consequential edge cases at the cheapest boundary that proves the real contract. Stub only external services when needed for determinism (noting what stays unproven); never mock the application behavior under test, and never add exports, flags, or hooks solely to test private internals.

## What to prune or repair

A test's existence, speed, or ability to fail does not justify keeping it. Target:

- Unit or component tests duplicated by a focused journey or integration test.
- Trivial helper checks, exact copy/config inventories, and assertions fragile to behavior-preserving refactors.
- Assertion-free runs, self-comparisons, or expected outputs computed by the code under test.
- Mocks supplying the asserted behavior, negative cases rejected by unrelated guards, or test names promising behavior never asserted.
- Orphaned test-only production exports, seams, and fixtures with no remaining callers.

Preserve real contracts (exact bytes, paths, provider fields, migrations, security, accounting, data integrity) at one appropriate boundary rather than duplicating them across layers.

## Safety boundaries

- Check callers and git history before calling any test or production seam obsolete.
- Establish replacement proof before deleting consequential coverage; delete zero-value tests outright without inventing replacements (stating why), and retain uncertain consequential coverage while reporting the gap.
- For bug regressions, demonstrate the pre-fix failure when practical. Treat a failing retained test as a possible product defect, not a deletion candidate.

## Source

Adapted from OpenClaw's Test Audit skill (`openclaw/openclaw`, `.agents/skills/test-audit/SKILL.md`), copyright © 2026 OpenClaw Foundation, under the MIT License. See [LICENSE](LICENSE).
