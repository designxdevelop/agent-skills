---
name: legal-compliance-checker
description: >-
  Audit app legal compliance before launch across six risks (COPPA, third-party
  fonts, session replay/CIPA, CAN-SPAM, auto-renewal/ROSCA, DMCA). Use only
  when asked for a legal or compliance audit.
---

# Legal Compliance Checker

Run an evidence-backed engineering audit of six common launch risks: children's privacy, third-party fonts, session replay, marketing email, subscription auto-renewal, and copyright safe harbor for user uploads. This is a focused checklist, not legal certification—reserve disputed legal interpretations and business decisions for counsel.

## Scope jurisdictions first

Default provisionally to **US-only scope** (including applicable state laws—never default to California-only or assume global GDPR). Inspect product docs, storefronts, checkout countries, marketing, operator establishments, and data flows; separate verified market evidence from assumptions, and ask for missing business facts without stalling inspection.

English copy, US incorporation, USD pricing, or a US-only disclaimer does not prove geographic restriction, and mere public accessibility does not establish GDPR scope. Read [references/international.md](references/international.md) when non-US establishment, targeting, users, or monitoring appear (noting a US-only app may still send data to overseas processors).

## Inspect against live law

Read [references/six-checks.md](references/six-checks.md) and trace relevant frontend, backend, SDK initialization, deployed config, vendor settings, templates, and user flows. Never send real marketing mail, charge customers, or upload sensitive production data to test a flow.

Verify current primary sources for the audit date and jurisdiction (effective dates, amendments, vacated rules, thresholds, exemptions, and court decisions)—the linked sources are starting points, not frozen law. Record uncertainty whenever research or runtime verification is unavailable.

- Never treat absent evidence as a confirmed violation, or a policy page as proof that runtime behavior matches it.
- Never quote copied penalty figures, per-session multipliers, invented dollar estimates, or compliance scores.
- Prioritize by exposure, data sensitivity, and reachable behavior.

## Remediation boundaries

Audit requests authorize inspection and recommendations; implement fixes only when requested. Never invent a postal address, legal entity, age policy, consent wording, retention period, or registered agent, and never submit filings, pay fees, publish, or mutate production vendor settings without explicit authorization. Verify actual runtime, network, or data behavior for every fix—changed copy alone does not verify compliance.

## Output

Lead with consequential findings and market scope, then summarize checked risks in a table (`Check | Applicability | Result | Evidence | Next action`). Separate verified facts from assumptions and counsel/owner dependencies, and flag out-of-scope risks encountered (accessibility, state privacy rights, health/financial data) rather than declaring the app compliant.
