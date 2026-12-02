# Security boundaries

This is a library of deterministic server-side primitives, not an anti-cheat product.

| Threat | Required integration control |
| --- | --- |
| Forged damage or target | Compute damage and validate target on the server |
| Remote spam | Derive player identity from the Roblox callback; use per-action rate limits |
| Duplicate or out-of-order actions | Scope ReplayWindow to a trusted session and action stream; reset only on legitimate session changes |
| Item duplication | Use authoritative inventory ownership and atomic persistence outside this library |
| Unbounded memory or work | Cap live entities, remove departed players, bound queries and per-frame work |
| Client-controlled clock | Use a trusted monotonic server clock or simulation tick |
| Untrusted contributions | Review changes; CI has read-only token access and no persisted checkout credentials |

Rate limiting and sequence checking do not authenticate users or replace permission checks. SpatialHash stores points, not colliders; its result must be followed by authoritative geometry and line-of-sight checks. FixedStep drops excess catch-up time to protect frame budgets; applications must choose appropriate simulation semantics. Callbacks must be non-yielding. No production multiplayer security assessment has been performed.

TransactionLedger is an in-memory transfer primitive, not a real-money or DataStore ledger. A full receipt table rejects new transfers; do not clear it to bypass idempotency. HitRegistry expires active attack IDs and cannot prevent replay across sessions; generate fresh IDs on the server. PityCounter state and actual grants must be committed together by the integration. Never accept arbitrary client amounts, receipt IDs or roll outcomes.
