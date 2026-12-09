# 0007 — Defer External Ads, Payments and Storage Providers

**Status:** Accepted
**Date:** 2026-12-09

## Context

The product brief describes marketplace, payment, advertising and storage
capabilities, but also requires self-hosting and forbids third-party hosted
services. Those goals conflict for common providers.

## Decision

- Do not integrate AdMob or any external ad service. Document the deferral in
  `docs/operations/ADS_SETUP.md`.
- Do not integrate a hosted payment aggregator. Marketplace and finance stages
  remain unimplemented until a self-hosted/compatible path is approved.
- Do not integrate hosted object storage; use the built-in database storage only
  for development-scale content.
- Never simulate payment success or advertising to appear complete.

## Consequences

- The product cannot process real payments yet, and no revenue flow is claimed.
- The catalogue and learning foundation can proceed without external
  dependencies.
- A future payment decision needs legal/tax/provider review and a new ADR.
- If the business later approves external providers, these decisions must be
  explicitly superseded with a privacy/security review.
