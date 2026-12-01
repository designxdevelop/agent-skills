---
name: ui-text-audit
description: >-
  Audit interface copy across a project and remove text that does not help
  users decide or act. Use when screens feel wordy or the user asks to trim
  redundant labels, descriptions, or other UI text.
---

# UI Text Audit

Find and remove user-facing text that does not help the user decide or complete a task, while keeping text that carries genuinely new information. Honor narrower user scope (specific routes, screens, components, or a diff); if the user asks for an audit or review only, stop after delivering the candidate table without editing files.

## 1. Inventory screens in scope

List every user-facing screen, page, modal, drawer, and flow step in scope so nothing is missed.

## 2. Scan against the pattern catalog

Collect candidates before editing. Use this catalog as your primary lens:

| #  | Pattern | Test | Action |
|----|---------|------|--------|
| 1  | **Eyebrow restates heading** — labels like "STEP 2 OF 4" or "SETTINGS · ACCOUNT" above a heading that already names the screen | Does the eyebrow add information the heading lacks (e.g., progress the heading omits)? | If no, remove the eyebrow. If yes, keep it. |
| 2  | **Heading + subheading say the same thing** — "Manage your team" / "Add, remove, and manage members of your team" | Does the subheading add a fact or action the heading doesn't? | If no, remove the subheading or merge the pair into one line. |
| 3  | **Explanatory text describes what's visible** — "Use the form below to update your profile" above a profile form | Can the user see what to do without this sentence? | If yes, remove it. |
| 4  | **Section heading for a single item** — "Your selection" above one item, "Results" above one result | Can this section only ever hold one item? (Verify from the data source; never guess.) | If yes, remove the heading. If it can hold multiple items, keep it. |
| 5  | **Confidence badge / internal-system label** — "HIGH CONFIDENCE", "STRONG MATCH" | Can the user take a different action based on this label? | If no, remove it. |
| 6  | **Disclaimer that duplicates a confirm step** — "Don't worry, nothing changes until you confirm" when a confirm step exists | Does the UI already have a confirmation gate? | If yes, remove the disclaimer. If no, keep the disclaimer (optionally note the missing confirmation gate in the report). |
| 7  | **Redundant nested label** — a `<summary>` says "Add extra notes", the revealed `<label>` says "Extra notes" | Does the inner label add information beyond the summary? | If no, remove the visible inner label while keeping an accessible name on the input (e.g., `aria-label` or `aria-labelledby`). |
| 8  | **Same data presented multiple ways** — "75%", "About 75% of items match", "Strong match" | Is the same fact stated more than once? | Keep one presentation (number + brief label) and remove the rest. |
| 9  | **Filler footer text** — "More details will be available after this step" | Does this text help the user decide what to do now? | If no, remove it. |
| 10 | **Verbose button label** — "Approve this improvement", "Mark as not relevant" | Is the context already clear from the surrounding UI? | If yes, trim to a short verb or verb + object: "Approve", "Skip", "View draft". |

## 3. Validate candidates

For each candidate, ask: **does removing this text make it harder for the user to complete the task?** If yes, keep it.

Never remove:
- Progress indicators when the heading does not already convey progress.
- Error messages and validation hints.
- Accessibility labels (`aria-label`, `sr-only` text, `alt` text).
- Text that provides genuinely new information the user cannot infer from the surrounding UI.

## 4. Apply changes and verify

This skill removes copy; it does not rewrite or refactor. Never restructure component hierarchy, reorder elements, change behavior, or introduce new copy (except merging a heading + subheading into one line or shortening a button label).

For each confirmed removal:
1. Check all call sites before removing text or slots inside shared components.
2. Remove the text along with CSS rules, classes, styled-component blocks, or imports that only served it.
3. Update orphaned i18n/locale keys or text-matching tests if affected.
4. Run the project's build/lint/typecheck/test verification and fix any breakage before reporting.

## 5. Report

Deliver a per-screen summary table so the user can review and revert individual cuts:

| Screen | Pattern # | What was removed | Reason |
|--------|-----------|------------------|--------|
