---
name: derive-client
description: >-
  Derive a small HTTP client or CLI from browser network traffic. Use when a
  website lacks a suitable API client, or the user asks to capture a HAR and
  turn an observed browser flow into reusable direct requests.
---

# Derive Client

Capture a real browser session as a HAR (or start from an existing HAR), extract the meaningful API calls, and derive a thin HTTP client or CLI so later work hits HTTP directly instead of driving a browser every time.

Skip this workflow when a public OpenAPI spec or official SDK already covers the need, the task is a one-off click with no reuse value, or the user only wants a screenshot or UI walkthrough. If the site's terms or the user forbid reverse engineering, stop and report rather than proceeding.

## 1. Define the target flow

Before opening a browser, confirm the smallest flow that covers the user's goal: target verbs, success signal, auth model (logged-out, cookie, OAuth, or API key), and output shape (library or CLI). Ask if the scope is unclear.

## 2. Capture traffic as HAR

If the user has not already supplied a HAR, drive the browser through **only** the target happy path (prefer programmatic capture—Playwright `recordHar`, CDP Network domain, or browser MCP export—over manual DevTools):

1. Enable "Preserve log" when the flow navigates; avoid unrelated tabs and clicks.
2. Save the raw HAR outside the repository (for example `/tmp/<site>-<flow>.har`) or in a path confirmed to be gitignored.

## 3. Redact secrets locally before reading

Treat every HAR as credentialed until proven otherwise. **Run a local script or command to scrub secret values before reading any raw HAR contents into model context**, and never commit or paste raw HARs, cookies, tokens, or session dumps.

Preserve header **names** so the auth shape stays visible while replacing values for:
- `Authorization`, `Cookie`, `Set-Cookie`, `X-API-Key`, `X-CSRF-Token`, and similar auth headers
- JWTs (`eyJ...`), API keys (e.g., `AKIA...`, `sk_live_`/`sk_test_`), refresh tokens, and session IDs in query strings or bodies

Document where live credentials come from at runtime (env vars or a user-controlled session export)—never hardcode them in generated code, fixtures, or examples.

## 4. Filter noise and inventory endpoints

Drop static assets (`.js`, `.css`, images, fonts, source maps), analytics/ads/tag managers, CORS `OPTIONS` preflights, and telemetry beacons.

Keep API-shaped traffic (JSON, GraphQL, or form/RPC calls to product API hosts) and cluster one sample per `METHOD + normalized path` (collapsing IDs like `/users/42` → `/users/{id}`) or per GraphQL operation name for `POST /graphql` endpoints.

Produce a short inventory table (`Method`, `Path / Operation`, `Role`, `Auth`, `Request notes`, `Response notes`). If the inventory is empty, re-capture with clearer filters or a longer flow—never invent endpoints or fields.

## 5. Derive the client

Implement a thin client in the repository's or user's chosen language/runtime from the inventory alone—prefer a few solid commands over a full-site mirror:

- **Transport**: one shared request helper for base URL, headers, and error handling.
- **Auth**: mirror the observed cookie jar, bearer token, or header set from env/user config; fail fast with a clear message if auth is missing.
- **Methods**: one function or CLI subcommand per user-facing verb (`search`, `getCart`, `checkout`), named after intent rather than raw paths.
- **Types**: infer request/response types from captured payloads and mark uncertain fields optional.
- **CLI contract** (when building a CLI): emit JSON on stdout, human-readable messages on stderr, and exit non-zero on HTTP or auth failures so callers can pipe to `jq`.

## 6. Verify against the live API

1. Replay read-only verbs directly with the user's real auth and diff status codes and response shapes against the HAR samples.
2. Before replaying state-mutating calls (`POST`, `PUT`, `PATCH`, `DELETE`—such as placing orders, sending messages, or deleting records), confirm with the user or target a safe test/staging action.
3. Fix path, header, or body mismatches until the client matches observed traffic, then run the user's goal through the client without browser automation (unless auth bootstrap or CAPTCHA still requires it).

If replay fails with `401`/`403`, diagnose and fix auth acquisition; do not silently fall back to permanent browser automation.

## 7. Hand off

Deliver:
- Client or CLI entrypoint and how to pass runtime auth
- Endpoint inventory from step 4
- Explicit caveats: this is an unofficial client against private endpoints that can drift (re-capture a HAR when calls break), and the user is accountable for complying with the site's terms of service
