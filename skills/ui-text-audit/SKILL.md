---
name: ui-text-audit
description: >-
  Audit interface copy across a project and remove text that does not help
  users decide or act. Use when screens feel wordy or the user asks to trim
  redundant labels, descriptions, or other UI text.
---

# UI Text Audit

Find and remove user-facing text that does not help users decide or complete a task, while keeping text that carries genuinely new information. Honor narrower user scope (specific routes, screens, components, or a diff); if the user asks for an audit only, stop after delivering the candidate table without editing files.

## Pattern catalog

Scan every user-facing screen, page, modal, drawer, and flow step in scope against this lens:

| # | Pattern | Test | Action |
| --- | --- | --- | --- |
| 1 | **Eyebrow restates heading** — "STEP 2 OF 4" or "SETTINGS · ACCOUNT" above a heading that already names the screen | Does the eyebrow add info the heading lacks (e.g., progress)? | If no, remove it. |
| 2 | **Heading + subheading repeat each other** — "Manage your team" / "Add, remove, and manage members of your team" | Does the subheading add a fact or action? | If no, remove it or merge into one line. |
| 3 | **Explanatory text describes what's visible** — "Use the form below to update your profile" | Can the user see what to do without it? | If yes, remove it. |
| 4 | **Section heading for a single item** — "Your selection" above one item | Can this section only ever hold one item? (Verify from the data source; never guess.) | If yes, remove the heading. |
| 5 | **Confidence badge / internal label** — "HIGH CONFIDENCE", "STRONG MATCH" | Can the user take a different action based on it? | If no, remove it. |
| 6 | **Disclaimer duplicating a confirm step** — "Nothing changes until you confirm" when a confirm gate exists | Does the UI already have a confirmation gate? | If yes, remove the disclaimer. |
| 7 | **Redundant nested label** — `<summary>` says "Add extra notes", revealed `<label>` says "Extra notes" | Does the inner label add info beyond the summary? | If no, remove visible inner label while keeping an accessible name (`aria-label` / `aria-labelledby`). |
| 8 | **Same data shown multiple ways** — "75%", "About 75% match", "Strong match" | Is the same fact stated more than once? | Keep one presentation (number + brief label). |
| 9 | **Filler footer text** — "More details will be available after this step" | Does it help the user decide what to do now? | If no, remove it. |
| 10 | **Verbose button label** — "Approve this improvement", "Mark as not relevant" | Is context already clear from surrounding UI? | Trim to short verb or verb + object ("Approve", "Skip"). |

**Never remove:** progress indicators not conveyed by the heading, error messages/validation hints, accessibility labels (`aria-label`, `sr-only`, `alt`), or text that provides genuinely new information the user cannot infer from the UI.

## Editing boundaries & verification

- This skill removes copy; do not restructure component hierarchy, reorder elements, change behavior, or introduce new copy (beyond merging a heading + subheading or shortening a button label).
- Check all call sites before cutting text or slots in shared components.
- Clean up CSS rules, classes, imports, orphaned i18n keys, or text-matching tests that only served the removed copy.
- Run the project's build/lint/typecheck/test verification before reporting.

## Report

Deliver a per-screen summary table (`Screen | Pattern # | What was removed | Reason`) so the user can review and revert individual cuts.
