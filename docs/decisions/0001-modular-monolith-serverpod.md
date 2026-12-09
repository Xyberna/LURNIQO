# 0001 — Modular Monolith on Dart/Serverpod

**Status:** Accepted
**Date:** 2026-12-07

## Context

LURNIQO must use Dart and Flutter across the stack, run self-hosted, and avoid
unjustified distributed infrastructure. The team is small and the product is at
foundation stage.

## Decision

Build a modular monolith:

- Flutter client for Android, iOS and web.
- Serverpod 4.2.0 backend generating a typed Dart client.
- PostgreSQL for persistence.
- One deployable process, split internally into identity, access, users,
  catalogue and audit modules.

Do not introduce Kubernetes, Kafka, Elasticsearch or microservices without a
measured requirement and a new ADR.

## Consequences

- Fast iteration and a shared type-safe contract.
- A single failure domain and vertical scaling until measured otherwise.
- Module boundaries are conventions plus folder/package structure, not network
  boundaries; discipline and reviews matter.
- A future split must preserve the API contract and migration path.
