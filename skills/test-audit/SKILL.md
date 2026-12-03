---
name: test-audit
description: >-
  Simplify test suites around focused end-to-end journeys and API/database contracts,
  pruning redundant unit and component tests. Use when writing substantive tests or
  reviewing, simplifying, or pruning an existing suite.
---

# Test Audit

Prefer a small suite of focused E2Es that proves the product works. Optimize for
confidence and maintenance burden across the whole suite, not the number of
individually defensible tests. Keep scope tied to the user's task; an ordinary
edit is not a repository-wide audit.

## Choose the strongest useful boundary

- **Focused E2Es own user-visible behavior:** critical journeys, navigation,
  forms, approval flows, and downloads. Give each test one clear outcome through
  the real application; avoid giant all-purpose journeys and setup-heavy repeats
  for minor variations.
- **API/database integration tests own server contracts:** authorization,
  persistence, accounting, idempotency, and failure recovery, using real local
  storage where practical.
- **Unit tests are selective exceptions:** complex parsing, algorithms, evidence
  rules, serialization, or consequential edge cases hard to exercise reliably at
  a stronger boundary. Require a concrete reason for isolation.
- **Simple component and helper tests are first candidates for removal:**
  rendering, labels, ordinary callbacks, navigation wiring, trivial transforms,
  and private call shapes rarely need separate tests once a focused journey
  covers them.

Do not recreate every deleted unit case as an E2E—pick representative journeys
and put consequential edge cases at the cheapest boundary that proves the real
contract. Every extra layer must add distinct regression protection. Stub only
external services when needed for determinism (noting what stays unproven);
never mock the application behavior under test.

## Value check and audit candidates

Before adding or retaining a test, establish the observable outcome, a credible
regression it catches, why a stronger boundary does not already own it, and the
maintenance cost (setup, mocks, fixtures, seams). Prefer extending an existing
owner over adding a suite; skip tests for trivial reversible edits; never add
exports, flags, or hooks solely to test private internals. For bug regressions,
show the pre-fix failure when practical.

A test's existence, speed, or ability to fail does not justify keeping it.
Prioritize pruning or repairing:

- Unit/component tests duplicated by a focused journey or integration test.
- Trivial helper checks, exact copy/config inventories, and assertions fragile
  to behavior-preserving refactors.
- Assertion-free runs, self-comparisons, or expected outputs computed by the
  code under test.
- Mocks supplying the asserted behavior, negative cases rejected by unrelated
  guards, or names promising behavior never asserted.
- Test-only production exports and fixtures with no remaining owner.

Preserve real contracts (exact bytes, paths, provider fields, migrations,
security, accounting, data integrity) at one appropriate boundary rather than
duplicating them across layers.

## Workflow

1. For broad audits, baseline the suite, map critical journeys and server
   contracts, and check callers/history before calling any test obsolete.
2. Assign intended owners and classify candidates as retain, repair,
   consolidate, or remove. Remove zero-value tests without inventing
   replacements (stating why the detail needs no protection); retain uncertain
   consequential coverage temporarily and report the gap.
3. Work in reviewable batches, one ownership boundary at a time. Establish
   replacement proof before deleting existing coverage, and remove orphaned
   test-only seams after checking callers.
4. Run focused checks and required verification, confirming relocated assertions
   fail for the intended regression where feasible. Treat a failing retained
   test as a possible product defect, not a deletion opportunity.

## Handoff

Report:
- Maintenance reduced and any production seams simplified.
- Tests retained, repaired, consolidated, or removed (path, test name, credible
  failure, and surviving owner for changed items).
- Surviving E2E/integration owners and why remaining unit tests warrant
  isolation.
- Checks run, unresolved risks, and pre-existing vs. audit-introduced failures.

## Source

Adapted from OpenClaw's Test Audit skill (GitHub repository `openclaw/openclaw`, file `.agents/skills/test-audit/SKILL.md`),
copyright © 2026 OpenClaw Foundation, under the MIT License. See [LICENSE](LICENSE).
