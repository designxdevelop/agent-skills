# Harness detection and invocation

Read this before launching a reviewer. Use only the ids below or an id a live catalog printed. Never invent an id.

## Reviewer ids and effort

| Reviewer | Id | Medium effort | CLI |
| --- | --- | --- | --- |
| Opus 5.5 | `claude-opus-5-5` | `--effort medium` | `claude` |
| GPT-6.1 Sol | `gpt-6.1-sol` | `-c model_reasoning_effort="medium"` | `codex` |
| Gemini 4 Carbon | `google/gemini-4-carbon#medium` (OpenCode, default) / `gemini-4-carbon-medium` (Cursor, fallback) | effort is in the id | `opencode`, else `agent` |

Claude Code, Codex, and Antigravity subagents stay on their own lab's models, so each reviewer runs through its own lab's CLI. From Cursor, OpenCode, or another multi-provider host that supports read-only cross-lab delegation, a read-only native subagent using a model id printed by that catalog is fine; otherwise use the CLI below.

## Detect binaries and auth

```bash
command -v claude codex opencode agent cursor-agent
opencode models | grep gemini-4-carbon
claude auth status
codex login status
agent status
```

`claude auth status` and `codex login status` exit 1 when logged out. `agent status` can exit 0 while printing `Not logged in`; read the text. `agent` is the Cursor binary; some installs expose `cursor-agent` instead.

| Gap | Setup to report |
| --- | --- |
| `claude` missing / logged out | `curl -fsSL https://claude.ai/install.sh \| bash` / `claude auth login` |
| `codex` missing / logged out | `curl -fsSL https://chatgpt.com/codex/install.sh \| sh` / `codex login` |
| `agent` missing / logged out | `curl https://cursor.com/install -fsS \| bash` / `agent login` |
| `opencode` missing or its catalog lacks `google/gemini-4-carbon` | Fall back to Cursor. In OpenCode, `/connect` adds the Google provider |
| Cursor account also lacks `gemini-4-carbon-medium` | Quote `agent models`. The reviewer is empty |

## Invocations

Write the brief to a file outside the repo first. Pass the file; do not expand the diff into the shell command. `review_brief` is an absolute path.

Opus 5.5:

```bash
cat "$review_brief" | claude -p --model claude-opus-5-5 --effort medium \
  --tools "Read,Grep,Glob" --permission-mode dontAsk --output-format text \
  "Perform the adversarial review in the piped brief. Do not edit files. Return findings only."
```

GPT-6.1 Sol:

```bash
codex exec -m gpt-6.1-sol -c model_reasoning_effort="medium" --sandbox read-only \
  --ephemeral --output-last-message "$review_out" - < "$review_brief"
```

Gemini 4 Carbon, default through OpenCode when `opencode models` prints `google/gemini-4-carbon`:

```bash
opencode run --agent plan --model "google/gemini-4-carbon#medium" --file "$review_brief" \
  "Perform the adversarial review in the attached brief. Do not edit files. Return findings only."
```

Gemini 4 Carbon fallback through Cursor when OpenCode is missing or lacks the model:

```bash
agent -p --mode=ask --model gemini-4-carbon-medium --output-format text --trust \
  "Read ${review_brief} and perform that adversarial review. Do not edit files. Return findings only."
```

The `#medium` suffix is the OpenCode variant (`provider/model#variant`).

Never pass `--dangerously-skip-permissions`, `--permission-mode bypassPermissions`, `--sandbox workspace-write`, `--sandbox danger-full-access`, `--dangerously-bypass-approvals-and-sandbox`, `--approve-for-me`, `--force`, `--yolo`, or `--auto`.

Sources: [Claude Code CLI reference](https://code.claude.com/docs/en/cli-reference), [Codex CLI reference](https://developers.openai.com/codex/cli/reference), [Cursor CLI parameters](https://cursor.com/docs/cli/reference/parameters), [OpenCode CLI](https://opencode.ai/docs/cli/).
