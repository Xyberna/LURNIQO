# 0003 — Vendor and Patch Serverpod for Bind Address

**Status:** Accepted (host-specific; re-evaluate on upgrade)
**Date:** 2026-12-07

## Context

Two host constraints appeared:

1. Upstream Serverpod 4.2.0 hardcodes an `anyIPv6` bind, so the API could not be
   restricted to loopback.
2. The native `relic_native` adapter crashes with `SIGILL` in
   `relic_server_bind` on this CPU/host.

The API must not listen on a public interface.

## Decision

- Vendor Serverpod 4.2.0 at `server/vendor/serverpod/`.
- Patch it to honour `SERVERPOD_BIND_ADDRESS`.
- Copy its `migrations/` directory from the pub cache so
  `serverpod create-migration` resolves the `serverpod_*` tables.
- Set `httpAdapter: io` in `config/*.yaml` to avoid `relic_native` on this host.

## Consequences

- Development and production can bind to `127.0.0.1`.
- The patch is a maintenance liability: re-check it on every Serverpod upgrade
  and upstream the change where possible.
- `httpAdapter: io` is a workaround, not a performance recommendation. If
  `relic_native` is fixed and verified, revisit this ADR.
- The vendored tree must stay isolated and documented.
