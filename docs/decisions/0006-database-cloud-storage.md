# 0006 — Use Built-in Database Cloud Storage

**Status:** Accepted (development; revisit before media launch)
**Date:** 2026-12-07

## Context

The brief forbids external storage providers. Serverpod integrates a
`DatabaseCloudStorage` that keeps bytes in PostgreSQL. A separate
`serverpod_cloud_storage` dependency was previously considered.

## Decision

- Use Serverpod's built-in `DatabaseCloudStorage` for the `public` and `private`
  storage ids.
- Remove the `serverpod_cloud_storage` dependency.
- Do not register any managed or third-party storage provider.

## Consequences

- No external data processor is introduced.
- Large files, previews and high-throughput delivery will strain PostgreSQL;
  this is acceptable only until a measured need requires a self-hosted object
  store.
- The storage tables exist, but no upload/quarantine/download workflow is
  implemented yet.
- Revisit with an ADR before accepting real content files or large media.
