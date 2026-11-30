---
name: fimo-work-routing
description: Decide which work belongs in Fimo agents and Routines and which should use a Codex or Claude Code subscription with Fimo MCP. Use when auditing Fimo automation, setting up a routine, or deciding how to build a page on a Fimo site.
---

# Route Fimo work

Use Fimo AI credits for ongoing site operations that benefit from Fimo's schedules, site events, or connected data. SEO and GEO checks, broken-link monitoring, accessibility checks, CMS maintenance, and scoped updates to existing content usually fit.

Use the user's Codex or Claude Code subscription to build new pages, write full new page drafts, redesign layouts, or make substantial changes to routes, components, or schemas. Work in the linked checkout and use Fimo MCP for supported site context and operations. Use the documented Fimo CLI for operations MCP does not expose. Load the current Fimo workflow and framework guidance when implementing.

For mixed work, have Fimo report the opportunity and supporting evidence. Hand the page brief or code change to Codex or Claude Code. A routine that proposes topics can stay in Fimo if it stops at the brief. A routine that starts a second routine to write the page crosses that boundary.

## Audit existing agents and Routines

1. List the sites in scope. Use Fimo Studio or the current CLI's `fimo agents list` and `fimo agents show` to inspect enabled and paused routines, schedules, event triggers, and saved instructions. Look for calls to other routines and review recent runs where the instructions are ambiguous.
2. Keep bounded recurring operations. For a custom routine that starts page work, narrow it to a report or brief if that still serves the user's goal. If a built-in routine cannot be narrowed, pause the trigger and pause the downstream writer if needed. Use Studio's Active switch when available. Pausing prevents scheduled and event runs, while manual runs are still available.
3. Re-read the settings after changes and report the sites checked and what changed. Check existing runs separately if the user wants in-flight work stopped. Reading settings and run history is enough for an audit, so avoid triggering a paid chat or run as a test.
