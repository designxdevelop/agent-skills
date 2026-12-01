---
name: fimo-work-routing
description: Route Fimo site work between Fimo agents and Routines and an external agent harness (Claude Code, Codex, or the user's preferred harness) with Fimo MCP. Use when deciding where a site task belongs, handing off Fimo research or briefs for implementation, or auditing Fimo agents and Routines.
---

# Route Fimo work

Scope and context drive where work runs, not whether it is one-off or recurring: a one-off search scan can stay in Fimo, while a recurring redesign still belongs in the external harness.

- **Keep in Fimo**: lightweight site research, bounded upkeep, and Routines that benefit from Fimo's schedules, site-change triggers, or connected site data. Examples include one-off search or SEO/GEO scans, broken-link monitoring, accessibility checks, CMS maintenance, and scoped updates to existing content.
- **Move to the external agent harness** (Claude Code, Codex, or the user's preferred harness): heavy implementation or work that requires deeper project context. Examples include new pages, full page drafts, layout or recurring redesigns, and substantial changes to routes, components, or schemas.

## Research-to-brief handoff

Make the handoff explicit when Fimo research or a Routine finds something worth pursuing:

1. Carry the **finding, sources, and brief** out of Fimo into Claude Code, Codex, or the user's preferred harness.
2. In the external harness, combine that material with the rest of the project context (the linked checkout, codebase, brand/product context, and current Fimo docs) to investigate, draft, or implement the change.
3. Use Fimo MCP (`https://api.fimo.ai/api/mcp`) for authorized site access when needed, and the documented Fimo CLI for operations MCP does not expose.
4. Once the change ships, let Fimo resume monitoring through its Routines.

## Built-in Content workflow and Routine audits

Fimo's built-in Content workflow (the Content agent and its Routines) can identify uncovered search topics and draft full pages as proposals. A Routine that proposes topics or prepares a brief fits DXD's research-to-brief workflow; a Routine that drafts full pages or triggers a downstream writer Routine crosses the handoff boundary.

When auditing existing agents and Routines so the handoff happens at the brief:

1. List the sites in scope. Use Fimo Studio or the current CLI (`fimo agents list`, `fimo agents show`, `fimo agents runs`, and `fimo agents read`) to inspect enabled and paused Routines, schedules, site-change or event triggers, saved instructions, and recent run history. Look for full-page drafting or calls to other Routines, especially where instructions are ambiguous.
2. Keep bounded recurring operations active. Narrow custom Routines so they stop at a report or brief when that still serves the user's goal. If a built-in Routine (such as the Content workflow's page-drafting Routine) cannot be narrowed to a brief, pause or switch it off in Fimo Studio—and pause any downstream writer Routine if present. Pausing stops scheduled and event-triggered runs while leaving manual runs available.
3. Re-read the settings after changes and report the sites checked and what changed. Check in-flight runs separately if the user wants active work stopped. Inspecting settings, messages, and run history is sufficient for an audit; do not trigger a paid chat or run (`fimo agents send` or `fimo agents run`) as a test.
