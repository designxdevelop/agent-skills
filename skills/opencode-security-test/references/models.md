# Model selection

Read this when choosing an open-weight model for a security task. Run models through gateways that are already configured—local inference is optional.

## Gateway preference

1. **OpenCode Go** (`opencode-go/...`) — flat-rate when available
2. **OpenRouter** (`openrouter/...`) — broad open-weight catalog
3. **Baseten or another configured gateway** (e.g., `baseten/...`, `cloudflare-ai-gateway/...`, `opencode/...`)

Prefer zero-data-retention (ZDR) endpoints for sensitive code whenever the gateway offers them. Record the exact `provider/model` ref used in the final report.

## Live discovery

Always inspect the live catalog rather than relying on stale static scores:

- `opencode models` lists every configured provider and exact model ID.
- OpenRouter catalog: `curl -s https://openrouter.ai/api/v1/models | jq -r '.data[].id' | grep -Ei 'deepseek|glm|kimi|qwen|gpt-oss'`

## Family guidance

When choosing from live open-weight options:

- **Vulnerability discovery & exploit development:** DeepSeek and GLM frontier reasoning models (e.g., current `deepseek-*` or `glm-*` releases on OpenCode Go / OpenRouter) are strong all-round starting points.
- **Remediation & patching:** Kimi, DeepSeek, Qwen, and GLM frontier open-weight models perform well on code fixes.
- **Triage & high-volume scanning:** Fast open-weight models (`*-flash` or `gpt-oss-*`) keep latency and cost low.

If you consult external security benchmarks (such as Cyberrouter, Aikido, UK AISI, or ExploitBench) for a long engagement, record the source and date alongside the chosen model.
