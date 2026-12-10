---
name: adversarial-review
description: >-
  Send a diff to Opus 5.5, GPT-6.2 Sol, and Gemini 4 Carbon for an adversarial
  bug review, then triage every finding. Use when the user asks for an
  adversarial review, a second model, or a cross-lab bug hunt.
---

# Adversarial review

A model reviewing its own diff misses bugs other families catch. Run this only when the user asks for it. The caller sends the scope to a cross-lab panel (Opus 5.5, GPT-6.2 Sol, and Gemini 4 Carbon) and answers every finding.

Read [references/harnesses.md](references/harnesses.md) before launching a reviewer for the live model IDs, effort flags, and read-only CLI invocations.

## Panel selection

Default reviewers to medium effort; adjust when diff risk or the user's request warrants it.

Identify the model ID this session is running and drop the matching panel seat (ignoring provider prefixes and effort suffixes) so the caller doesn't duplicate its own family. If the caller ID is unknown, drop nothing. Replace a seat only when the user explicitly names a substitute. Report which reviewers ran.

## Prepare the brief

Review the current branch against its base, including uncommitted changes—or only the files, commit, or PR the user named. Stop when there is no diff and no named files.

Write one brief in a fresh temporary directory outside the repository with the base, head, status, diff, and a short note on intended behavior. Redact tokens, keys, and `.env` values before writing. Send the same file to every reviewer.

Ask each reviewer for real bugs, security holes, wrong assumptions, missing tests, and regressions (style only when it hides one of those). Request findings only—`file:line`, severity (`blocker`, `high`, `medium`, `low`), and concrete reproduction or reasoning—with no file edits and no recursive delegation.

## Invoke the panel

Run reviewers independently and in parallel in read-only mode so no reviewer sees another's output. Capture stdout and exit status.

If a reviewer fails (missing binary, logged out, non-zero exit, empty reply, or non-finding output), leave that seat empty, quote the error and setup command from the reference, and continue with the remaining reviewers. Do not silently substitute your own pass or another model.

## Triage

Answer every finding, merging duplicates across reviewers and crediting who raised each. Either agree with a concrete fix plan or disagree with specific evidence (claims like "unlikely", "style", or "pre-existing" need proof). Order by severity.

Lead with a short verdict: scope reviewed, caller and active reviewers, any empty seats, how each was invoked, and whether any agreed findings should block. Apply fixes only when requested.
