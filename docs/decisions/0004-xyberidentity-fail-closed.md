# 0004 — XyberIdentity as Sole Identity, Fail Closed

**Status:** Accepted
**Date:** 2026-12-07

## Context

XyberIdentity is the mandatory identity source. LURNIQO must not implement local
password authentication, and authorization must never be bypassed by a provider
or database failure.

## Decision

- Authenticate every protected request with a signature-verified XyberIdentity
  access token.
- Map the verified `sub` to a local `AppUser`; store no credentials.
- Derive roles/permissions from the local database and source catalogue, never
  from token claims or request bodies.
- On any verification, provider or database failure, return unauthenticated.
- Expose `/identity/configuration` honestly, including `configured: false`.
- Keep production HTTPS mandatory and refuse insecure mode outside tests.

## Consequences

- Login is blocked until a client is registered; this is intentional and
  visible.
- A provider outage denies protected access rather than allowing it.
- Immediate revocation is limited to token expiry until introspection is wired.
- Local profile creation is idempotent and safely handles concurrent first
  logins.
