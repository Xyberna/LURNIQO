# XyberIdentity Setup

**Identity provider:** XyberIdentity (XYBERNA)
**Discovered issuer:** `https://xyberna-old-server-pc.tail787f56.ts.net:8443`
**Status:** Provider contract verified; **LURNIQO client registration is not
complete.** Login is therefore unavailable and protected endpoints fail closed.
**Last updated:** 2026-12-09

## 1. Verified provider contract

Fetched from:

```text
https://xyberna-old-server-pc.tail787f56.ts.net:8443/.well-known/openid-configuration
```

Observed values (2026-12-09):

| Property | Value |
|---|---|
| `issuer` | `https://xyberna-old-server-pc.tail787f56.ts.net:8443` |
| `authorization_endpoint` | `.../authorize` |
| `token_endpoint` | `.../token` |
| `userinfo_endpoint` | `.../userinfo` |
| `jwks_uri` | `.../.well-known/jwks.json` |
| `revocation_endpoint` | `.../revoke` |
| `introspection_endpoint` | `.../introspect` |
| `response_types_supported` | `["code"]` |
| `response_modes_supported` | `["query"]` |
| `grant_types_supported` | `authorization_code`, `refresh_token`, `client_credentials` |
| `subject_types_supported` | `["public"]` |
| `id_token_signing_alg_values_supported` | `["RS256"]` |
| `token_endpoint_auth_methods_supported` | `client_secret_post`, `client_secret_basic`, `none` |
| `code_challenge_methods_supported` | `["S256"]` |
| `scopes_supported` | `openid`, `profile`, `email` |
| `claims_supported` | `sub`, `name`, `preferred_username`, `email`, `email_verified` |

The server verifies access tokens, not ID tokens, against this contract.

## 2. What LURNIQO already verifies

Implemented in `token_verifier.dart` and `jwks_provider.dart`:

- discovery issuer equals the configured issuer;
- JWKS fetched over HTTPS (outside tests), cached with a TTL and refreshed once
  on an unknown `kid`;
- RS256 only; `none`, HMAC and unknown `crit` headers rejected;
- signature verified with `jose` against a key that is RSA, RS256-compatible and
  use=`sig`;
- exact `iss` match;
- `aud` contains the configured client id;
- non-empty `sub` (≤255 chars);
- `exp` required; `nbf` and `iat` checked with configurable clock skew;
- token length ≤16 KiB;
- `email_verified` respected; unverified email is not persisted;
- any failure returns unauthenticated (fail closed).

Permissions are **not** read from the token. They come from local roles.

## 3. Required client registration (missing)

An operator must register a LURNIQO client with XyberIdentity and supply:

| Item | Purpose | Current value |
|---|---|---|
| Client id | Token audience and OIDC client | **Missing** |
| Client type | Public (PKCE) vs confidential | **Undecided** |
| Redirect URI(s) | Authorization-code return | **Missing** |
| Allowed origins | Web login (if used) | **Missing** |
| Scopes | `openid profile email` | Provider supports them |
| Access-token lifetime | Revocation/expiry window | **Unknown** |
| Refresh-token policy | Session lifetime | **Unknown** |
| Introspection credentials | Active revocation checks | **Missing** |

Guessed client ids were tested and returned `unauthorized_client`. Do not guess
values; register the client with the provider owner.

### Recommended client shape

For the first usable flow, prefer a **public native client with PKCE `S256`** and
no client secret:

- redirect URI: a registered custom scheme or loopback URI owned by the app;
- no client secret stored on the device;
- access tokens validated by LURNIQO as above;
- short access-token lifetime, with refresh handled by the provider.

## 4. Network requirements

- Both the LURNIQO server and the client must reach the provider over the
  tailnet. The host is private (`*.ts.net:8443`), not a public endpoint.
- The LURNIQO server fetches discovery and JWKS directly from the issuer.
- Tailscale ACLs must permit the LURNIQO server to reach the provider's port
  8443.
- The API itself is exposed to clients through Tailscale Serve on port 443.
- Certificate trust must be valid on the tailnet; do not disable TLS
  verification.

Verify reachability from the server host:

```bash
curl -sS -m 10 \
  https://xyberna-old-server-pc.tail787f56.ts.net:8443/.well-known/openid-configuration
```

## 5. Browser / CORS finding

The provider currently does **not** support browser cross-origin token exchange:

- discovery responses have no `Access-Control-Allow-Origin` header;
- `OPTIONS /token` returns `405` with `Allow: POST`.

Consequences:

- A Flutter **web** app cannot complete a standard PKCE code exchange directly
  from the browser unless the provider adds CORS support.
- A native/mobile PKCE flow is the viable first login path.
- **Web login is intentionally disabled/pending** until a secure XyberIdentity
  web authentication design is established and approved.
- **Security constraint:** never store LURNIQO access/refresh tokens in
  browser JS-readable storage (`localStorage`/`sessionStorage`). Any future web
  auth must use an approved secure design (e.g. server-mediated flow + httpOnly
  secure cookies) with CSRF/state/PKCE protections and threat review.
- If web login is required, decide between:
  1. provider-side CORS allow-list for the registered web origin; or
  2. a server-side code exchange endpoint (confidential client) with a documented
     threat model and CSRF/state protections.

Do not work around this with an insecure proxy or by disabling state/PKCE.

## 6. Environment variables

Set on the server:

```bash
export XYBER_IDENTITY_ISSUER='https://xyberna-old-server-pc.tail787f56.ts.net:8443'
export XYBER_IDENTITY_CLIENT_ID='<registered-client-id>'
# optional tuning
export XYBER_IDENTITY_CLOCK_SKEW_SECONDS=60
export XYBER_IDENTITY_HTTP_TIMEOUT_SECONDS=5
export XYBER_IDENTITY_JWKS_CACHE_SECONDS=300
```

Do **not** set `XYBER_IDENTITY_ALLOW_INSECURE` in production.

## 7. Verification once registered

1. Start the server with the client id set.
2. `POST /identity/configuration` must return `configured: true`,
   `providerReachable: true` and the client id.
3. Complete a native PKCE login and obtain an access token.
4. Call `POST /session/me` with `Authorization: Bearer <token>`.
5. Confirm the response has a local `userId`, the expected roles, and that a
   fresh `app_users` row and default `student` role exist.
6. Confirm `/sellerCatalogue/myItems` returns 200 for the authenticated caller
   and still 401 without a token.
7. Confirm audit rows for `identity.profile.create` and
   `identity.role.default_grant`.
8. Test expiry and a tampered token: both must be rejected.

## 8. Open items

- Client registration and redirect URI scheme.
- Final token lifetime and refresh policy.
- Introspection/revocation wiring for immediate sign-out.
- Web login architecture given the CORS limitation.
- Provider outage behaviour test (fail closed).
- Rotation procedure for any client secret, if a confidential client is chosen.
