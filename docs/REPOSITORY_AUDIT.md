# Repository Audit (Stage 0)

**Date:** 2026-12-09
**Repository:** `/home/surjo/XYBERNA/LURNIQO`
**Auditor:** implementation agent
**Scope:** Existing repository, toolchain, architecture, tests, configuration and
delivery risks before broad changes.

> This audit records what actually exists and what was actually executed. It does
> not claim production readiness. Items marked **Not implemented** are absent
> from the repository, not merely unverified.

## 1. Repository state

The repository began as a documentation-first scaffold (`README.md`,
`LICENSE.md`, `OPENCODE_PROMPT.md`). At audit time the only committed baseline was
`5dc486e`; the application and server trees were untracked. A subsequent review
should commit the completed work described below.

```text
lurniqo/
├── apps/lurniqo_flutter/                Flutter client (Android, iOS, web)
├── server/lurniqo_server/               Serverpod workspace
│   ├── lurniqo_server_client/           Generated Dart client (do not edit)
│   └── lurniqo_server_server/           Server, models, migrations, tests
├── server/vendor/serverpod/             Vendored + patched Serverpod 4.2.0
├── assets/                              Source brand asset
├── docs/                                This documentation set
├── README.md
├── LICENSE.md                           Proprietary template (owner details TODO)
└── OPENCODE_PROMPT.md                   Staged engineering brief
```

### Existing configuration and generated artefacts

- `config/passwords.yaml` exists and is git-ignored. It currently contains the
  Serverpod scaffold-generated development/testing/staging/production database
  and service secrets. These are **placeholders and must be rotated** before any
  real deployment.
- `**/generated/`, `**/migrations/*.sql` (except `migration.sql`), `.serverpod/`,
  `build/` and `pubspec.lock` are git-ignored. Generated Serverpod code and the
  client package are reproducible from models and `serverpod generate`.
- No CI workflow is configured in the repository root. The generated Serverpod
  project contains a starter `.github/workflows` directory only.

## 2. Toolchain verified on this host

| Tool | Version | Evidence |
|---|---|---|
| Dart SDK | 3.12.2 (stable) | `dart --version` |
| Flutter | 3.44.6 (stable) | `flutter --version` |
| Serverpod CLI | 4.2.0 | `serverpod version` |
| PostgreSQL | Embedded Serverpod development instance | started by the server |
| Tailscale | installed at `/usr/bin/tailscale` | `tailscale ip -4` → `100.96.223.54` |

`relic_native` crashes with `SIGILL` inside `relic_server_bind` on this host.
`config/*.yaml` therefore set `httpAdapter: io` (pure Dart IO adapter). This is a
host-specific workaround, not a general recommendation; see
[`decisions/0003-vendored-serverpod-bind-address.md`](decisions/0003-vendored-serverpod-bind-address.md).

## 3. What is implemented and verified

### 3.1 Server foundation

- Serverpod 4.2.0 modular monolith with a generated typed client.
- API binds to `127.0.0.1:8006` in development and is intended to remain
  loopback-only behind Tailscale Serve.
- Health probes `/livez` and `/readyz` return `200` on the running development
  server.
- Startup wiring closes the JWKS HTTP client through Serverpod shutdown tasks.
- Production mode fails fast on a non-HTTPS identity issuer, and warns (without
  crashing) when no identity client id is configured.

### 3.2 Identity and access

- Strict RS256 token verification against a JWKS discovered from
  XyberIdentity: exact issuer, audience containment, `exp`/`nbf`/`iat`, subject,
  algorithm and JOSE header checks.
- Local profiles mapped from the verified `sub` claim; no local passwords and no
  credential hashes.
- Versioned role→permission catalogue in source; role rows only supply database
  identity and display metadata.
- Fail-closed authentication handler: any verification or database failure
  returns unauthenticated.
- `/identity/configuration` reports `configured: false` honestly while no client
  is registered.
- XyberIdentity **registration is not complete**; no client id, redirect URI or
  introspection credentials exist yet. Protected endpoints correctly reject
  unauthenticated calls with `401`.

### 3.3 Educational catalogue (Stage 3, partial)

Implemented and tested:

- Versioned taxonomy (boards, qualifications, classes, streams, subjects,
  resource types, languages) in `CatalogueRules`.
- `CatalogueItem` metadata and immutable `CatalogueItemVersion` snapshots.
- Draft → submit → review → publish/reject/request-changes/unpublish lifecycle.
- Owner isolation, reviewer permission gating, append-only audit records.
- Search, taxonomy filters, sorting and bounded pagination.
- Wildcard escaping for `ILIKE` search.
- Public, owner and reviewer endpoints, each failing closed.

**Not implemented:** private binary upload, content-signature validation,
quarantine/scanning, previews, authorised download and signed URLs. The
`DatabaseCloudStorage` tables exist from the Serverpod baseline but no upload
workflow is wired.

### 3.4 Flutter client

- Flutter app shell with responsive navigation, Riverpod 3 and go_router 16.
- Routes `/`, `/catalogue`, `/catalogue/:id`, `/profile`.
- Catalogue search/filter/pagination UI and detail screen behind a testable
  `CatalogueGateway`.
- Identity status card that renders the real backend state and explicitly says
  sign-in is unavailable until registration.
- In-memory bearer-token holder implementing the generated client's
  `ClientAuthKeyProvider`. Tokens are not persisted or logged.
- Brand asset from `assets/LURINQO Logo.png` is used as the app icon source.

**Not implemented:** the interactive OIDC PKCE login handoff, secure persistence
of tokens, seller authoring UI, review UI, marketplace, payments, learning
engine.

## 4. Verification executed (2026-12-09)

| Check | Command | Result |
|---|---|---|
| Server analysis | `dart analyze` | No issues found |
| Server formatting | `dart format --output=none --set-exit-if-changed .` | 42 files, 0 changed |
| Server tests | `dart test` | 45 tests passed |
| Flutter analysis | `flutter analyze` | No issues found |
| Flutter formatting | `dart format --output=none --set-exit-if-changed lib test` | 27 files, 0 changed |
| Flutter tests | `flutter test` | 23 tests passed |
| Flutter web build | `flutter build web --release` | succeeded |
| Live health | `GET /livez`, `GET /readyz` | 200, 200 |
| Public taxonomy | `POST /catalogue/taxonomy` | returns taxonomy |
| Public list | `POST /catalogue/list` | empty page, `total: 0` |
| Unknown public detail | `POST /catalogue/get` | `null` |
| Owner endpoint without auth | `POST /sellerCatalogue/myItems` | 401 |
| Review endpoint without auth | `POST /reviewCatalogue/queue` | 401 |

## 5. Risks and gaps

| Risk | Severity | Current control / next action |
|---|---|---|
| No XyberIdentity client registered | Blocking for login | Register client; obtain client id, redirect URIs, scopes, token lifetime, introspection credentials |
| Browser token endpoint has no CORS and `OPTIONS /token` returns 405 | Blocking for Flutter web login | Use the mobile/native PKCE flow first; web login needs provider CORS or a server-side code exchange decision |
| Production PostgreSQL not provisioned | Blocking for production | Provision PostgreSQL 16+ locally; replace embedded development database |
| Scaffold secrets in `config/passwords.yaml` | High | Rotate all database/service secrets; move to a secret manager or restricted file |
| No rate limiting on public/auth-adjacent endpoints | Medium | Add at the proxy or Serverpod layer before exposure |
| No private upload/quarantine pipeline | Medium | Required before accepting real content files |
| No CI workflow in repository root | Medium | Add format/analyze/test/build gates |
| Tailscale Serve not configured | Operationally blocking | Run the documented command on the production host and verify |
| Revocation only at token expiry | Medium | Add introspection/revocation once credentials exist; keep access-token lifetime short |
| Flutter Web SEO limits | Product | Documented; evaluate a server-rendered public layer before launch |
| No backup restoration test | High before production | Provision production DB, run and record restore drill |

## 6. Preservation guidance

- Do not edit `lib/src/generated/` or `lurniqo_server_client/`; regenerate.
- Do not hand-edit migrations except `migration.sql` for a verified data
  transformation; keep the resulting schema equal to `definition.sql`.
- Keep the vendored Serverpod patch isolated in `server/vendor/serverpod/` and
  re-evaluate it when upgrading.
- Never commit `config/passwords.yaml`, tokens, personal data or real payment
  details.

## 7. Stage conclusion

Stages 0–2 are implemented at foundation level. Stage 3 is implemented for
metadata, lifecycle, search and tests, but not for private file storage. Identity
integration is coded to the verified provider contract but is operationally
blocked on client registration. No later stage (marketplace, payments, learning,
subscriptions, deployment hardening) is complete.
