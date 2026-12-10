# Harness detection and invocation

Read this before launching a reviewer. Use only the IDs below or an ID printed by a live CLI catalog—do not invent IDs.

## Reviewer IDs and effort

| Reviewer | Model ID | Default effort flag | CLI |
| --- | --- | --- | --- |
| Opus 5.5 | `claude-opus-5-5` | `--effort medium` | `claude` |
| GPT-6.2 Sol | `gpt-6.2-sol` | `-c model_reasoning_effort="medium"` | `codex` |
| Gemini 4 Carbon | `google-ai-plan/gemini-4-carbon#medium` or `opencode/gemini-4-carbon#medium` (check `opencode models`) | effort is in the `#variant` suffix | `opencode` |

Single-lab hosts (Claude Code, Codex) keep subagents on their own lab's models, so invoke the other labs via their CLIs below. From OpenCode or another multi-provider host that supports read-only cross-lab delegation, a read-only native subagent with a live catalog ID is fine; otherwise use the CLI invocations below.

## Detect binaries and auth

```bash
command -v claude codex opencode
opencode models | grep gemini-4-carbon
claude auth status
codex login status
```

`claude auth status` and `codex login status` exit 1 when logged out.

| Gap | Setup to report |
| --- | --- |
| `claude` missing / logged out | `curl -fsSL https://claude.ai/install.sh \| bash` / `claude auth login` |
| `codex` missing / logged out | `curl -fsSL https://chatgpt.com/codex/install.sh \| sh` / `codex login` |
| `opencode` missing or catalog lacks `gemini-4-carbon` | Install OpenCode and `/connect` a Google or OpenCode provider; otherwise leave the seat empty |

## Invocations

Write the brief to an absolute path (`$review_brief`) outside the repo and pass the file instead of expanding the diff into the shell command. Keep every invocation strictly read-only—never pass permission-bypass, write-sandbox, or auto-approve flags.

Opus 5.5:

```bash
cat "$review_brief" | claude -p --model claude-opus-5-5 --effort medium \
  --tools "Read,Grep,Glob" --permission-mode dontAsk --output-format text \
  "Perform the adversarial review in the piped brief. Do not edit files. Return findings only."
```

GPT-6.2 Sol:

```bash
codex exec -m gpt-6.2-sol -c model_reasoning_effort="medium" --sandbox read-only \
  --ephemeral --output-last-message "$review_out" - < "$review_brief"
```

Gemini 4 Carbon (pick the exact `provider/gemini-4-carbon` printed by `opencode models`):

```bash
opencode run --agent plan --model "${gemini_provider}/gemini-4-carbon#medium" --file "$review_brief" \
  "Perform the adversarial review in the attached brief. Do not edit files. Return findings only."
```

Sources: [Claude Code CLI reference](https://code.claude.com/docs/en/cli-reference), [Codex CLI reference](https://developers.openai.com/codex/cli/reference), [OpenCode CLI](https://opencode.ai/docs/cli/).
