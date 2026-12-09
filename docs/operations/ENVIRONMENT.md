# Environment and Configuration

**Last updated:** 2026-12-09
**Applies to:** `server/lurniqo_server/lurniqo_server_server` and
`apps/lurniqo_flutter`.

> Values below are the actual variable names read by the code. Never commit real
> secrets. `config/passwords.yaml` is git-ignored and currently contains scaffold
> placeholders that must be rotated.

## 1. Toolchain

| Tool | Verified version |
|---|---|
| Dart | 3.12.2 |
| Flutter | 3.44.6 |
| Serverpod CLI | 4.2.0 |
| PostgreSQL | embedded for development/testing; PostgreSQL 16+ required for production |

## 2. Ports and endpoints

| Service | Address | Notes |
|---|---|---|
| Serverpod API (dev) | `127.0.0.1:8006` | loopback only |
| Serverpod API (prod) | `127.0.0.1:8006` behind Tailscale Serve on `:443` | loopback only |
| Serverpod Insights | `127.0.0.1:8081` | loopback only; optional |
| XyberIdentity | `https://xyberna-old-server-pc.tail787f56.ts.net:8443` | tailnet-private |
| Flutter web dev origin | `http://localhost:8007` | listed in `allowedOrigins` |

`SERVERPOD_BIND_ADDRESS` selects the bind interface. Development and production
must use `127.0.0.1`. This variable is supported by the vendored Serverpod patch.

## 3. Server environment variables

Read by `LurniqoConfig.fromEnvironment`:

| Variable | Default | Meaning |
|---|---|---|
| `XYBER_IDENTITY_ISSUER` | `https://xyberna-old-server-pc.tail787f56.ts.net:8443` | Exact OIDC issuer; must match discovery and token `iss` |
| `XYBER_IDENTITY_CLIENT_ID` | unset | Public OIDC client id; protected endpoints fail closed while unset |
| `XYBER_IDENTITY_CLOCK_SKEW_SECONDS` | `60` | Positive integer; allowed clock skew |
| `XYBER_IDENTITY_HTTP_TIMEOUT_SECONDS` | `5` | Positive integer; discovery/JWKS HTTP timeout |
| `XYBER_IDENTITY_JWKS_CACHE_SECONDS` | `300` | Positive integer; JWKS cache TTL |
| `XYBER_IDENTITY_ALLOW_INSECURE` | `false` | Only for loopback automated tests; do not set in production |
| `SERVERPOD_BIND_ADDRESS` | adapter default | Set to `127.0.0.1` |

Production startup fails if the identity issuer is not HTTPS (unless the insecure
test flag is set). A missing client id is a warning, not a crash: health checks
and the honest "not configured" metadata must still work.

## 4. Serverpod configuration files

Location: `server/lurniqo_server/lurniqo_server_server/config/`

| File | Purpose | State |
|---|---|---|
| `development.yaml` | loopback 8006, embedded PostgreSQL, `httpAdapter: io` | working |
| `test.yaml` | ephemeral embedded DB on port 0, `httpAdapter: io` | working |
| `production.yaml` | loopback 8006, local PostgreSQL 5432, Tailscale public host | template; host/database must be confirmed |
| `staging.yaml` | scaffold example hosts | **not configured** |
| `passwords.yaml` | database/service secrets (git-ignored) | scaffold placeholders; rotate |
| `generator.yaml` | Serverpod code generation | default |

Key settings:

- `apiServer.port: 8006`
- `apiServer.publicHost` / `publicPort` / `publicScheme` describe the externally
  visible origin.
- `database.host`, `port`, `name`, `user`, optional `dataPath` (embedded),
  `maxConnectionCount`.
- `applyMigrations` and `applyRepairMigration`.
- `maxRequestSize: 1048576` (1 MiB).
- `httpAdapter: io` (host-specific workaround).
- `allowedOrigins` for browser CORS.

## 5. Flutter build-time configuration

| Define | Default | Meaning |
|---|---|---|
| `LURNIQO_API_URL` | `http://127.0.0.1:8006/` | Absolute HTTP(S) API base URL; a trailing slash is added |

The app rejects relative or non-HTTP(S) values. Production builds must pass the
Tailscale HTTPS origin, for example:

```bash
flutter build web --release \
  --dart-define=LURNIQO_API_URL=https://xyberna-old-server-pc.tail787f56.ts.net/
```

## 6. Secrets

- `config/passwords.yaml` holds `development`, `test`, `staging` and
  `production` database/service secrets. The checked-in-on-disk values are
  scaffold placeholders. **Rotate every one before deployment.**
- A production secret manager or a root-owned file with restrictive permissions is
  required. Do not place secrets in `config/*.yaml` committed to source, Dart
  source, shell history or logs.
- The XyberIdentity client secret (if a confidential client is used) must live on
  the server only. A native/public client using PKCE may not need one.

## 7. Local development commands (verified)

```bash
# Server
cd server/lurniqo_server/lurniqo_server_server
export PATH="$PATH:$HOME/.local/state/Dart/install/bin"
SERVERPOD_BIND_ADDRESS=127.0.0.1 dart run bin/main.dart --mode development

# Server checks
dart analyze
dart format --output=none --set-exit-if-changed .
dart test

# Flutter
cd apps/lurniqo_flutter
flutter pub get
flutter analyze
dart format --output=none --set-exit-if-changed lib test
flutter test
flutter build web --release
```

The development database uses a Unix socket at
`.serverpod/development/run/.s.PGSQL.5432`. The path can exceed the Unix socket
limit; create a short symlink (for example `/tmp/opencode/pgsock`) when using
`psql`.

## 8. Required production configuration (not yet supplied)

- Verified production hostname and Tailscale Serve certificate.
- PostgreSQL host, database, least-privilege user and rotated password.
- `XYBER_IDENTITY_CLIENT_ID` and redirect URI registration.
- Secret storage location.
- Backup destination and retention policy.
- Monitoring/alert destination.

## 9. `.env.example`

The repository includes [`.env.example`](../../.env.example) containing variable
names and safe placeholders only. It is documentation, not runtime
configuration: Serverpod reads `config/*.yaml`, and Flutter reads build-time
`--dart-define` values. Never put real credentials in `.env.example`.
