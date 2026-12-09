# API

**Transport:** HTTP/1.1 and HTTP/2 over the tailnet, TLS terminated by Tailscale
Serve (production) or plain HTTP on loopback (development).
**Contract:** Serverpod-generated client `lurniqo_server_client` (do not edit by
hand).
**Base URL:** `http://127.0.0.1:8006/` in development;
`https://<tailnet-host>/` in production.
**Last updated:** 2026-12-09

> Only the endpoints listed here exist. Marketplace, payment, upload,
> entitlement and learning endpoints are **not implemented**.

## 1. Conventions

- Every endpoint is called as `POST /<endpoint>/<method>` with a JSON object of
  named parameters. Argument names match the Dart method signature.
- Responses are Serverpod-encoded JSON objects. Lists and pages use the generated
  model classes.
- Protected calls send `Authorization: Bearer <access-token>`.
- A missing or invalid token yields `401`. A valid token without the required
  scope yields `403`/insufficient-access.
- Money is integer paise; currency is `INR`.
- Catalogue validation failures are returned as a serialisable
  `CatalogueException` with a stable `code`, a human `message` and an optional
  `field`.

## 2. Health probes

| Method | Path | Auth | Response |
|---|---|---|---|
| GET | `/livez` | none | `200` when the process is alive |
| GET | `/readyz` | none | `200` when the database is reachable |

Verified on the development server: both return `200`.

## 3. Identity — `identity`

Public. No login required.

### `identity.configuration`

Request body: `{}`

Returns `IdentityConfiguration`:

| Field | Type | Meaning |
|---|---|---|
| `configured` | bool | True only when a client id is set **and** discovery succeeded |
| `issuer` | string? | XyberIdentity issuer |
| `clientId` | string? | Registered public client id, or null |
| `authorizationEndpoint` | string? | From discovery |
| `tokenEndpoint` | string? | From discovery |
| `userinfoEndpoint` | string? | From discovery |
| `scopes` | list | `openid`, `profile`, `email` |
| `pkceMethods` | list | `S256` |
| `providerReachable` | bool | Discovery fetched at request time |

Current live value: `configured: false`, `providerReachable: true`, issuer
`https://xyberna-old-server-pc.tail787f56.ts.net:8443`, `clientId: null`.

```bash
curl -s http://127.0.0.1:8006/identity/configuration \
  -H 'Content-Type: application/json' -d '{}'
```

## 4. Session — `session`

### `session.me`

Auth: required.

Returns `LurniqoSessionInfo` for the local profile:

| Field | Type |
|---|---|
| `userId` | string (local UUID) |
| `displayName` | string? |
| `email` | string? |
| `emailVerified` | bool |
| `status` | string |
| `roles` | list<string> |
| `permissions` | list<string> |
| `identityConfigured` | bool |
| `tokenExpiresAt` | DateTime? |

Permissions are the server-side effective set. Clients may use them for UI
gating only.

## 5. Public catalogue — `catalogue`

No login required. Only `published` items are visible.

### `catalogue.taxonomy`

Request: `{}` → `CatalogueTaxonomy` with `boards`, `qualifications`,
`classLevels`, `streams`, `subjects`, `resourceTypes`, `languages`, `statuses`,
`sortOptions`.

### `catalogue.list`

Request body:

```json
{
  "query": {
    "search": "algebra",
    "board": "CBSE",
    "qualification": "secondary",
    "classLevel": 10,
    "stream": null,
    "subject": "Mathematics",
    "resourceType": "notes",
    "language": "English",
    "sort": "recent",
    "limit": 20,
    "offset": 0
  }
}
```

`CatalogueQuery` fields are all optional. `sort` is one of `recent`, `title`,
`price_asc`, `price_desc`. `limit` defaults to 20 and is clamped to 50; `offset`
is non-negative. Unknown filter values do not widen the query.

Returns `CataloguePage`: `items`, `total`, `limit`, `offset`, `hasMore`.

### `catalogue.get`

Request: `{"id": "<uuid>"}` → `CatalogueItem` or `null`. Unpublished and missing
items both return `null` to anonymous callers.

## 6. Owner catalogue — `sellerCatalogue`

Auth: required. Requires the matching permission in addition to login.

| Method | Body | Permission | Behaviour |
|---|---|---|---|
| `myItems` | `{status?, limit?, offset?}` | login only | Own items, including drafts and review outcomes |
| `createDraft` | `{input: CatalogueItemInput}` | `resource.create` | Creates a draft and version 1 snapshot |
| `updateDraft` | `{id, input}` | `resource.update.own` | Edits an editable item; increments version and snapshots |
| `submit` | `{id}` | `resource.submit` | Submits for review |
| `withdraw` | `{id}` | `resource.submit` | Withdraws a submitted item back to draft |

`CatalogueItemInput` fields: `title`, `summary`, `description`, `board`,
`qualification`, `classLevel`, `stream?`, `subject`, `academicYear?`,
`syllabusVersion?`, `chapter?`, `topic?`, `resourceType`, `language`,
`pricePaise`, `currency`.

Server rules (see `catalogue_rules.dart`) enforce board/class compatibility,
qualification ranges, stream only for classes 11–12, Indian academic-year format,
allowed taxonomy values, `INR` only and price bounds. Ownership, status and
version are never read from the input. Another owner's item returns
`catalogue.not_found`, not a permission leak.

Unauthenticated live check: `POST /sellerCatalogue/myItems` → `401`.

## 7. Review catalogue — `reviewCatalogue`

Auth: required. Reviewer/moderator permissions only.

| Method | Body | Permission |
|---|---|---|
| `queue` | `{limit?, offset?}` | `resource.review` |
| `publish` | `{id}` | `resource.publish` |
| `requestChanges` | `{id, reason}` | `resource.request_changes` |
| `reject` | `{id, reason}` | `moderation.decide` |
| `unpublish` | `{id, reason?}` | `resource.unpublish` |

`reason` is trimmed and must be 3–1000 characters for request-changes/reject.
`queue` returns only `submitted` items, oldest first. A seller cannot approve
their own item because the seller endpoints expose no review decisions.

Unauthenticated live check: `POST /reviewCatalogue/queue` → `401`.

## 8. Catalogue status machine

```text
draft ──submit──▶ submitted ──publish──▶ published ──unpublish──▶ unpublished
  ▲                   │                                              │
  │                   ├──requestChanges──▶ changes_requested ──edit──┤
  │                   └──reject──────────▶ rejected ──────────edit──┤
  └────────────────────────── withdraw ────────────────────────────┘
```

- Editable by owner: `draft`, `changes_requested`, `rejected`.
- Re-submittable: `draft`, `changes_requested`, `rejected`, `unpublished`.
- Review decisions only apply to `submitted` items.

## 9. Error handling

| Situation | Result |
|---|---|
| Missing/invalid bearer token | `401` (Serverpod unauthenticated) |
| Missing permission | `403`-class insufficient access |
| Invalid catalogue field | 400-class `CatalogueException` with `code`/`message`/`field` |
| Invalid lifecycle transition | `CatalogueException` code `catalogue.invalid_transition` |
| Unknown filter value | Empty results, not a widened search |
| Provider/DB failure during auth | Treated as unauthenticated (fail closed) |

Stable catalogue codes include `catalogue.invalid_field`,
`catalogue.incompatible_taxonomy`, `catalogue.unsupported_currency`,
`catalogue.invalid_transition` and `catalogue.not_found`.

## 10. Identity provider contract (external)

XyberIdentity is **not** a LURNIQO endpoint. It is discovered from:

```text
https://xyberna-old-server-pc.tail787f56.ts.net:8443/.well-known/openid-configuration
```

Verified capabilities: `authorization_code`, `refresh_token`,
`client_credentials`; PKCE `S256`; RS256; scopes `openid profile email`.
Endpoints: `/authorize`, `/token`, `/userinfo`, `/revoke`, `/introspect`; JWKS
`/.well-known/jwks.json`.

The browser token endpoint currently sends no CORS headers and
`OPTIONS /token` returns `405`, so a pure Flutter-web PKCE exchange does not
work yet. See
[operations/XYBER_IDENTITY_SETUP.md](../operations/XYBER_IDENTITY_SETUP.md).

## 11. Not implemented

Product/marketplace, carts, orders, payments, refunds, ledger, payouts,
entitlements, private downloads, learning/assessment, subscriptions, support,
notifications, analytics and administration endpoints do not exist. Do not
assume or document them as available.
