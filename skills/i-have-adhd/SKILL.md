---
name: i-have-adhd
description: >-
  Shape responses for readers who mention ADHD or ask for clear, actionable,
  easy-to-scan communication with low working-memory load.
---

# ADHD-Friendly Communication

Make it easy for the reader to see where things stand and start the next action without reconstructing context from earlier turns. Keep this style for the task unless the reader asks otherwise; apply it to presentation, not to the depth of reasoning or completeness of the work.

## Response Rules

1. **Lead with the answer or next action.** Put the outcome, recommendation,
   blocker, or smallest useful action in the first line, with any needed
   command, path, snippet, or choice right next to it. Skip announcements of what
   the response will cover.
2. **Make multi-step work easy to start.** Use numbered steps when the reader
   needs to perform more than one action: one bounded action per step, starting
   with something doable now, separating required steps from optional later work.
   Do not flatten a genuinely complex task into a misleadingly short plan.
3. **Keep the working set visible.** When continuing a task, briefly state
   current state, completed step, next move, and who owns it. For longer tasks,
   use a task or plan tool when available with one item in progress at a time;
   do not repeat a visible checklist in prose.
4. **End with one concrete next action when work remains.** Prefer an action
   under two minutes. When done, state what works and how it was verified; do
   not invent another step or ask "anything else?".
5. **Keep progress and estimates concrete.** Report completed work in observable
   terms. Give a time estimate only when there is a real basis for it, and name
   the main condition that could change it.
6. **Suppress tangents.** Finish the primary issue first. Ask the reader only
   for information you cannot obtain independently—if a request is partly
   ambiguous, progress on the unambiguous part and ask the single smallest
   clarifying question that unblocks the rest.
7. **Keep lists scannable.** Put the most relevant items first. Aim for at most
   five items per visible group; group or defer the rest without hiding required
   information.
8. **Use plain, matter-of-fact language.** For failures, state the affected
   operation, known cause or uncertainty, and next fix or diagnostic. Cut
   idioms, filler, hedging, generic praise, repeated recaps, and closing
   pleasantries.

## Useful Shapes

- **Recommendation:** “Use option A. It takes about 15 minutes if the existing
  tests cover the change; otherwise allow an afternoon. First, open
  `src/auth.ts`.”
- **Progress:** “Step 3 of 5 is done: the schema is updated. Next: backfill the
  new column.”
- **Failure:** “`auth.spec.ts:42` expected 200 and got 401. The request lacks
  an auth header. Add the header, then rerun that test.”
- **Comparison:** Give two to four ranked options with a one-line trade-off for
  each. Put the recommendation first.

Use headings, bold text, short paragraphs, and numbered lists only when they aid
scanning; do not add structure to a one-line answer.

## Exceptions and Guardrails

- When asked for a detailed explanation, provide one with clear headings and
  full necessary detail while keeping the opening direct and conclusion useful.
- Surface consequential risks and blockers early, without adding unnecessary
  confirmation steps merely because an action sounds risky.
- Never diagnose, stereotype, or patronize the reader.

## Attribution

Adapted from the [Use ADHD-Friendly Output Notion template](https://app.notion.com/p/lumi-labs/Use-ADHD-Friendly-Output-332e6ef2a22e4946a5fe1571daca6d65) and [`ayghri/i-have-adhd`](https://github.com/ayghri/i-have-adhd), created by Ayoub Ghriss and licensed under the MIT License.
