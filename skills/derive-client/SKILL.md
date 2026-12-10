---
name: derive-client
description: >-
  Derive a small HTTP client or CLI from browser network traffic. Use when a
  website lacks a suitable API client, or the user asks to capture a HAR and
  turn an observed browser flow into reusable direct requests.
---

# Derive Client

Capture a real browser session as a HAR (or start from an existing HAR), extract the API calls, and build a thin HTTP client or CLI so future work hits HTTP directly instead of driving a browser every time.

Skip this when a public OpenAPI spec or official SDK already covers the need, the task is a one-off click, or the user only wants a screenshot/walkthrough. If site terms or the user forbid reverse engineering, stop and report.

## Capture & scrub secrets first

- Capture only the smallest target happy path using the host's native browser automation tool, Playwright `recordHar`, CDP Network domain, or a user-supplied HAR (enable Preserve Log across navigations). Save raw HARs outside the repository (e.g. `/tmp/<site>-<flow>.har`) or in a confirmed gitignored path.
- **Hard security boundary:** Treat every HAR as credentialed. Run a local script or command to scrub secret values **before** reading any raw HAR contents into model context, and never commit or paste raw HARs, cookies, tokens, or session dumps.
- Preserve header **names** while redacting values for `Authorization`, `Cookie`, `Set-Cookie`, `X-API-Key`, `X-CSRF-Token`, JWTs (`eyJ...`), API keys (`AKIA...`, `sk_live_`/`sk_test_`), refresh tokens, and session IDs in query strings or bodies. Document runtime credential sources (env vars or user-controlled session export)—never hardcode them.

## Filter & build

- Drop static assets (`.js`, `.css`, images, fonts, source maps), analytics/ads/tag managers, CORS `OPTIONS`, and telemetry beacons. Cluster API calls by `METHOD + normalized path` (or GraphQL operation name) and build strictly from observed traffic—never invent endpoints or fields.
- Keep the client focused on the user's target verbs rather than mirroring the entire site. When building a CLI, emit JSON on stdout, human diagnostics on stderr, and exit non-zero on HTTP or auth failures so callers can pipe to `jq`.

## Live replay & handoff

- Replay read-only verbs directly with the user's runtime auth and verify status codes and response shapes match the HAR. If replay fails with `401`/`403`, fix auth acquisition—do not silently fall back to permanent browser automation.
- Confirm with the user (or target a safe test/staging action) before replaying state-mutating calls (`POST`, `PUT`, `PATCH`, `DELETE`).
- Hand off the entrypoint, runtime auth usage, endpoint summary (concise table when covering multiple endpoints), and caveats (unofficial private endpoints can drift and require a fresh HAR; user is responsible for site ToS compliance).
