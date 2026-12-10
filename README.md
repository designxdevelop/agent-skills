# agent-skills

Reusable skill definitions for AI coding agents. Each skill is a structured Markdown file that gives an agent the instructions, workflow, and guardrails it needs to perform a specific task — setting up CI, reviewing a diff, watching a pull request, and so on.

Skills are designed to be portable across Codex, Claude Code, Cursor, OpenCode, Antigravity, and other agent routers. The YAML frontmatter in each file provides the trigger metadata agents use to decide when to load the skill.

## Quick start

On this machine, refresh the installed skills from this checkout:

```bash
./scripts/sync-all-agent-config.sh
```

Then ask your agent to use a skill by name, for example:
`Use pr-babysit to watch this pull request until it is merge-ready.`

For a separate installation, follow [Plugin](#plugin). Use either local sync or
the plugin, not both, to avoid duplicate skills.

## Available Skills

| Skill                                                                  | Description                                                                                                                   |
| ---------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------- |
| [adversarial-review](skills/adversarial-review/SKILL.md)               | Send a diff to Opus 5.5, GPT-6.2 Sol, and Gemini 4 Carbon for an adversarial bug review, then triage every finding |
| [ci-verify-setup](skills/ci-verify-setup/SKILL.md)                     | Set up a project-level verification command and matching CI workflow                                                          |
| [data-oriented-design](skills/data-oriented-design/SKILL.md)         | Redesign profiled hot data structures with flat arrays, index handles, struct-of-arrays, bitsets, and no caches |
| [derive-client](skills/derive-client/SKILL.md)                         | Capture browser traffic as HAR, then derive a reusable HTTP/CLI client instead of driving the browser every time              |
| [dxd-code-review](skills/dxd-code-review/SKILL.md)                     | Run an extremely strict DXD-style maintainability review for abstraction quality, giant files, and spaghetti-condition growth |
| [fimo-work-routing](skills/fimo-work-routing/SKILL.md) | Keep lightweight research, bounded upkeep, and Routines in Fimo; hand off briefs for heavy or deeper-context work to an external harness via Fimo MCP |
| [hot-path-audit](skills/hot-path-audit/SKILL.md)                     | Scan hot paths for sequential awaits, whole-row reads, redundant URL parsing, per-call regexes, and large-JSON key reads       |
| [i-have-adhd](skills/i-have-adhd/SKILL.md)                             | Shape responses for ADHD-friendly reading with direct outcomes, bounded actions, and visible state                            |
| [learn](skills/learn/SKILL.md)                                         | Learn from Codex and OpenCode sessions to propose evidence-backed skill and instruction improvements                          |
| [legal-compliance-checker](skills/legal-compliance-checker/SKILL.md) | Audit six app compliance risks with US-first scope and targeted international coverage |
| [opencode-security-test](skills/opencode-security-test/SKILL.md)     | Run authorized security testing with ranked open-source models in OpenCode, in-session or delegated                        |
| [pr-babysit](skills/pr-babysit/SKILL.md) | Watch or repair PRs with existing monitors, one writer, and safe merge and stack handling |
| [quick-fix-deploy-sync](skills/quick-fix-deploy-sync/SKILL.md)         | Fast-forward sync production and staging branches for hotfixes, backports, and quick deploys                                  |
| [repo-drift-cleanup](skills/repo-drift-cleanup/SKILL.md)               | Replace enforceable agent-facing prose with code, types, lints, and tests, pruning dead prose (with optional blinded ablation eval) |
| [test-audit](skills/test-audit/SKILL.md)                               | Prefer focused E2Es and API/database contracts; prune redundant unit and component tests                    |
| [ui-text-audit](skills/ui-text-audit/SKILL.md)                         | Audit every screen for redundant, verbose, or unnecessary UI text and remove what doesn't help the user                       |

## Skill Format

Each skill lives in `skills/<name>/SKILL.md` with YAML `name` and `description`
fields. The name matches the directory; the description identifies when to load it.

The body contains only guidance that changes useful decisions: local conventions,
non-obvious tool procedures, preferences, and concrete acceptance criteria. Choose
headings and checklists to fit the task rather than repeating a fixed template.
Keep substantial conditional procedures in linked references and state when to
read them. Preserve real safety constraints without repeating generic policy in
every skill.

```
agent-skills/
├── skills/<name>/SKILL.md          # canonical skills
├── .claude-plugin/                 # Claude Code plugin + marketplace
├── .codex-plugin/plugin.json       # Codex plugin
├── assets/                         # public plugin logo and composer icon
├── .cursor-plugin/                 # Cursor plugin + marketplace
├── .agents/plugins/marketplace.json  # Codex marketplace
├── scripts/
│   ├── sync-plugin-packaging.py    # aligned plugin version bumps
│   ├── verify.py                  # local and CI verification
│   ├── check-markdown.py          # local links and whitespace
│   ├── build-openai-submission.py  # public skills-only ZIP
│   ├── sync-agent-symlinks.sh
│   ├── sync-pstack-skills.sh
│   └── sync-all-agent-config.sh
├── AGENTS.md
└── README.md
```

## Adding a Skill

1. Check the current inventory for overlap, then create `skills/<skill-name>/SKILL.md`.
2. Add precise YAML routing metadata and the task-specific instructions it needs.
3. Update the Available Skills table when adding, removing, or changing a skill's scope.
4. Run `python3 scripts/sync-plugin-packaging.py` to bump all plugin manifest versions.
5. Run `python3 scripts/verify.py` to check Markdown, frontmatter, packaging, and the submission ZIP.
6. Run `./scripts/sync-agent-symlinks.sh` to refresh custom skill links, or install the
   local hooks once with `./scripts/install-local-githooks.sh`.
7. Commit the skill and the manifest bumps together, with an imperative message such
   as `Add <skill-name> skill`.

## Verification

Run the same checks locally as CI:

```bash
python3 scripts/verify.py
```

This checks Markdown whitespace and local link targets, tests the Markdown
checker, validates plugin packaging, and builds and verifies the public
submission ZIP in `dist/`. External URLs and link fragments are not checked.

For Markdown-only edits, run `python3 scripts/check-markdown.py`.

## Plugin

Website update notifications and activation instructions are documented in
[website sync](docs/website-sync.md).

The same skills ship as the `dxd-skills` plugin for teammates and other machines.
Skills load namespaced, for example `dxd-skills:pr-babysit`.

| Tool        | Marketplace file                   | Install                                                                                             |
| ----------- | ---------------------------------- | --------------------------------------------------------------------------------------------------- |
| Claude Code | `.claude-plugin/marketplace.json`  | `/plugin marketplace add designxdevelop/agent-skills`, then `/plugin install dxd-skills@dxd-skills` |
| Codex       | `.agents/plugins/marketplace.json` | Add this repo as a plugin marketplace, then install `dxd-skills`                                    |
| Cursor      | `.cursor-plugin/marketplace.json`  | Add this repo as a plugin marketplace, then install `dxd-skills`                                    |

On a machine that already runs `sync-all-agent-config.sh`, the global symlinks load the
same skills, so installing the plugin as well gives duplicate entries.

### Public OpenAI submission

Run `python3 scripts/build-openai-submission.py` from the repository root. It checks
the plugin packaging, then creates `dist/dxd-skills-<version>-openai-submission.zip`
with the Codex plugin manifest, canonical skills, and branding assets. Upload that ZIP through
the OpenAI Platform's **Skills only** plugin submission flow. The `dist/` folder is
ignored by Git; build a fresh ZIP after each version bump. The ZIP includes
`PRIVACY.md`; the listing links to the published policy at
[designxdevelop.com/agent-skills/privacy](https://designxdevelop.com/agent-skills/privacy). Keep that page
and the packaged policy aligned, and publish the page before submitting.

## Global Agent Config

This repo is the source of truth for machine-wide agent configuration on Austin's machines.

| Path in repo  | Sync target                                                  | Purpose                                             |
| ------------- | ------------------------------------------------------------ | --------------------------------------------------- |
| `skills/*/`   | `~/.agents/skills/*` and the Cursor, Claude, Codex, OpenCode, and Antigravity spokes T3 Code reads | Custom DXD skills                                   |

Run a full sync anytime:

```bash
./scripts/sync-all-agent-config.sh
```

Audit the active roots without changing them:

```bash
./scripts/audit-agent-skills.sh
```

Default sync runs `./scripts/sync-agent-symlinks.sh` for custom skills and unlinks
any PStack copies from the shared hub so Codex, Claude, OpenCode, Antigravity, and
T3 do not load the Cursor plugin catalog.

Add `--with-pstack` only if you intentionally want that catalog back in every
harness:

```bash
./scripts/sync-all-agent-config.sh --with-pstack
```

T3 Code nightly does not read `~/.config/agents/skills`. It discovers skills from
the connected provider: Cursor reads `~/.cursor/skills`, `~/.agents/skills`,
`~/.codex/skills`, and `~/.claude/skills` (and those same directories under the
session working directory); Claude reads `~/.claude/skills`; Codex reads
`~/.codex/skills`, `~/.agents/skills`, and its installed plugins; OpenCode reads
`~/.config/opencode/skills`; Antigravity reads `~/.gemini/config/skills`. The
sync script links each skill into installed spoke directories. A leftover directory
symlink at `~/.config/agents/skills` is not that discovery path.

See [AGENTS.md](AGENTS.md) for the full file format specification and style guidelines.
