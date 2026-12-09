# 0005 — Versioned Catalogue Taxonomy in Source

**Status:** Accepted
**Date:** 2026-12-07

## Context

The catalogue needs boards, qualifications, classes, streams, subjects, resource
types and languages. A fully normalised taxonomy schema adds joins and admin
tooling before the product needs them, while free-text values would let clients
invent invalid taxonomy.

## Decision

- Define the taxonomy and validation rules in
  `catalogue_rules.dart` as the single source of truth.
- Store the selected taxonomy values as validated text columns on
  `catalogue_items` and snapshots.
- Reject unknown values and incompatible combinations (board/class,
  qualification/class, stream only for classes 11–12).
- Keep public identifiers stable so normalised taxonomy tables can replace the
  storage later without an API break.

## Consequences

- No taxonomy admin UI or join tables yet.
- Changing allowed values requires a code change and a migration/backfill plan
  for existing rows.
- Validation is consistent for public filters and authoring.
- The design is intentionally revisitable without changing the client contract.
