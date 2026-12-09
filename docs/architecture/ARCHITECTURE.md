# Architecture

**Status:** Baseline implemented through Stage 3 (catalogue metadata). Later
domains are not implemented.
**Last updated:** 2026-12-09

## 1. Style

LURNIQO is a **Dart/Flutter modular monolith**:

- one Flutter client codebase for Android, iOS and web;
- one Serverpod 4.2.0 backend process;
- one PostgreSQL database;
- one self-hosted host, exposed privately through Tailscale.

No Kubernetes, message broker, search cluster or microservice split is
introduced. Such additions require a measured requirement and an ADR.

## 2. Runtime topology

```text
 tailnet client (Flutter Android / iOS / web)
                │  HTTPS (tailnet only)
                ▼
   Tailscale Serve on the production host
   https://<host>.<tailnet>.ts.net:443
                │  reverse proxy
                ▼
   Serverpod API  127.0.0.1:8006   (loopback only)
        │                 │
        │                 └── XyberIdentity (OIDC discovery + JWKS)
        │                     https://xyberna-old-server-pc.tail787f56.ts.net:8443
        ▼
   PostgreSQL (local, production 16+; embedded in development)
```

- The API **never binds to a public interface**. `SERVERPOD_BIND_ADDRESS`
  selects the bind address; development and production documentation use
  `127.0.0.1`.
- Tailscale Serve terminates TLS and proxies to the loopback port. No external
  load balancer or managed platform is used.
- XyberIdentity is reached over the tailnet; it is not exposed publicly.

## 3. Repository and module boundaries

```text
apps/lurniqo_flutter/                 Presentation + application + data gateways
  lib/app/                            Config, router, theme, shell
  lib/core/                           Networking, token store, errors, shared widgets
  lib/features/<feature>/             domain / data / application / presentation
  test/                               Widget and unit tests

server/lurniqo_server/
  lurniqo_server_server/lib/src/
    config/                           Environment-derived runtime config
    identity/                         Token verifier, JWKS, discovery, auth handler
    access/                           Permissions, roles, principal, request guards
    users/                            Profiles and authenticated session endpoint
    catalogue/                        Taxonomy, models, service, three endpoints
    audit/                            Append-only audit log service
    runtime/                          Process-wide dependency wiring
    generated/                        Serverpod-generated (never edit)
  migrations/                         Reviewed Serverpod migrations
  test/                               Unit + integration tests
  lurniqo_server_client/              Generated client package (never edit)

server/vendor/serverpod/              Patched Serverpod 4.2.0 (see ADR 0003)
```

Each feature owns its domain rules. Endpoints are thin: they authenticate,
authorise, validate the boundary and delegate to a service. Authorization never
comes from a request body.

## 4. Request lifecycle (protected call)

1. Serverpod receives the request and reads the bearer token.
2. `XyberIdentityAuthenticationHandler` calls `TokenVerifier.verify`.
3. The verifier selects an RS256 key from the cached JWKS (refreshing once on an
   unknown `kid`), verifies the signature, then validates `iss`, `aud`, `sub`,
   `exp`, `nbf` and `iat`.
4. `ProfileService.ensureProfile` maps the verified `sub` to a local `AppUser`,
   refreshing only provider-verified email/display name and the last-seen
   timestamp. It grants the least-privileged `student` role when no valid role
   exists.
5. The handler builds Serverpod `AuthenticationInfo` with the **local user id**
   and the permission scopes derived from database roles.
6. The endpoint calls `RequestAccess.requireUserId` / `requirePermission`.
7. The service performs the operation and writes an audit record where required.

Any failure in steps 2–5 returns `null`, which Serverpod treats as
unauthenticated. Authorization fails closed.

## 5. Identity and RBAC

- Identity source: XyberIdentity OIDC (`authorization_code`, `refresh_token`,
  `client_credentials`; PKCE `S256`; RS256).
- No local password authentication, password reset or credential storage.
- Roles and permissions are **versioned in source** (`permissions.dart`).
  Database rows store role identity and assignments only; an unknown or stale
  role code expands no permission.
- `super_admin` is the only role holding every permission.
- Role changes require `user.role.assign` and are audited (the assignment
  endpoint is not yet exposed).
- The client may use permissions from `/session/me` for UI gating but cannot
  enforce them.

## 6. Catalogue design

- `CatalogueItem` is the educational record; the commercial product is modelled
  separately in a later stage.
- Every create/edit writes an immutable `CatalogueItemVersion` snapshot.
- Status machine: `draft → submitted → published | changes_requested | rejected`,
  with `unpublished` and re-submission paths.
- Public API exposes only `published` items; unpublished records are
  indistinguishable from missing ones.
- Owner API proves ownership with the authenticated user id.
- Reviewer API requires explicit scopes (`resource.review`,
  `resource.request_changes`, `moderation.decide`, `resource.publish`,
  `resource.unpublish`).
- Taxonomy is validated in source. Normalised taxonomy tables are deferred; the
  public identifiers are stable so they can be migrated later.
- Search escapes `%`, `_` and `\` before building an `ILIKE` pattern.
- Pagination defaults to 20 and clamps to 50; offset is non-negative.
- Prices are integer paise, currency `INR` only.

## 7. Flutter architecture

- Riverpod 3 providers for dependencies and feature state.
- go_router 16 with a `ShellRoute` and stable route names.
- Feature folders split domain/data/application/presentation.
- `CatalogueGateway` and `IdentityGateway` interfaces keep widgets testable
  without a backend.
- `AppConfig` reads `LURNIQO_API_URL` at build time and validates it is
  absolute HTTP(S).
- `SessionTokenStore` implements the generated client's
  `ClientAuthKeyProvider`; it holds a bearer token in memory only.

## 8. Configuration and secrets

- Non-secret runtime configuration comes from environment variables
  (`LurniqoConfig`) and Serverpod `config/<mode>.yaml`.
- Secrets come from `config/passwords.yaml` (git-ignored) or the service
  manager. Scaffold values must be rotated.
- Production fails fast on a non-HTTPS identity issuer and warns when identity is
  unregistered.

## 9. Observability

- Serverpod session logs (`serverpod_session_log`) persist request metadata.
- The audit log records security-relevant actions without tokens or payloads.
- Health: `/livez` (process liveness) and `/readyz` (database readiness).
- Error monitoring, metrics dashboards and alerting are **not yet configured**.

## 10. Deployment model

See [operations/DEPLOYMENT.md](../operations/DEPLOYMENT.md). The supported shape
is a single host running PostgreSQL, the Serverpod process on
`127.0.0.1:8006`, and Tailscale Serve in front. Static Flutter web assets may be
served by the same proxy or a separate loopback static server once a decision is
recorded.

## 11. Known architectural limits

- Serverpod's `DatabaseCloudStorage` stores bytes in PostgreSQL; it is suitable
  for small development volumes, not large media or high-throughput delivery.
- A single process with one future-call worker does not scale horizontally
  without a shared database and job strategy.
- Flutter Web is not an SEO-first public catalogue layer.
- Token revocation is limited to expiry until introspection/revocation is wired.
