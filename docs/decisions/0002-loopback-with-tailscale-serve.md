# 0002 — Loopback API behind Tailscale Serve

**Status:** Accepted
**Date:** 2026-12-07

## Context

The API must run solely on the XYBERNA server and be reachable by tailnet
clients, without a public listener, managed load balancer or hosted platform.

## Decision

- Bind Serverpod to `127.0.0.1:8006`.
- Terminate TLS and expose the API with Tailscale Serve on the production host.
- Keep Insights and PostgreSQL on loopback as well.
- Never bind the API to `0.0.0.0` or a public interface.

## Consequences

- The attack surface is limited to the tailnet and Tailscale ACLs.
- Operators must run `tailscale serve --bg http://127.0.0.1:8006` on the
  production host and verify with `tailscale serve status`.
- If Tailscale is down, the service is unreachable; this is acceptable for the
  private deployment model.
- The Flutter client's production `LURNIQO_API_URL` must use the Tailscale HTTPS
  origin.
