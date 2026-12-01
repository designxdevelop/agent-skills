---
name: adversarial-review
description: >-
  Send a diff to Opus 5.5, GPT-6.1 Sol, and Gemini 4 Carbon (all at medium
  effort) for an adversarial bug review, then triage every finding. Use when
  the user asks for an adversarial review, a second model, or a cross-lab bug
  hunt.
---

# Adversarial review

A model reviewing its own diff misses bugs other families catch. Run this only when the user asks for it. The caller sends the scope to a panel of reviewers from three labs and answers every finding.

Read [references/harnesses.md](references/harnesses.md) before launching a reviewer. That file has the model ids, the effort flags, and the invocations each CLI actually accepts.

## Panel

| Reviewer | Id | Effort |
| --- | --- | --- |
| Opus 5.5 | `claude-opus-5-5` | medium |
| GPT-6.1 Sol | `gpt-6.1-sol` | medium |
| Gemini 4 Carbon | `google/gemini-4-carbon#medium` (OpenCode) / `gemini-4-carbon-medium` (Cursor fallback) | medium |

Every reviewer runs at medium effort. Do not raise or lower it unless the user asks.

Name the model id this session is already running. Drop the reviewer whose model matches it (ignoring provider prefixes and effort suffixes); the caller is that seat. An unknown caller id drops nothing. An explicit user override replaces a reviewer only when the replacement is named. Say which reviewers ran.

## Prepare the brief

Review the current branch against its base, including uncommitted changes. When the user names files, a commit, or a PR, review that scope instead. Stop when there is no diff and no named files.

Write one brief in a fresh temporary directory outside the repository. Include the base, head, status, and diff, plus a short note on what the change is supposed to do. Redact tokens, keys, and `.env` values before writing. Send the same file to every reviewer.

The brief tells the reviewer to hunt for real bugs, security holes, wrong assumptions, missing tests, and regressions. Style comments are in scope only when they conceal one of those. The reviewer returns findings only, each with `file:line`, severity (`blocker`, `high`, `medium`, or `low`), and a concrete repro or the reasoning that would let someone reproduce it. It does not edit the tree and does not delegate the review again.

## Invoke the panel

Run the reviewers independently and in parallel; no reviewer sees another's findings. Keep every reviewer read-only. Capture each stdout and exit status.

A missing binary, a failed login, a non-zero exit, an empty reply, or a reply that is not a finding list leaves that reviewer empty. Quote the error and the setup command from the reference. Do not replace it with your own pass or a different model. Continue with the reviewers that answered, and name the empty ones in the verdict.

## Triage

Answer every finding. Merge duplicates across reviewers and note who raised each. Agree and give a concrete fix plan, or disagree and give the specific reason. "Unlikely", "style", or "pre-existing" needs the evidence that makes it so. Order by severity.

Lead with a short verdict: what was reviewed, which caller and reviewers ran, which were empty, how each was invoked, and whether any agreed findings should block. Then list the triaged findings. When a reviewer reports none, say so. Apply fixes only when the user asked for them.
