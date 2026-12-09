# Deployment

**Status:** Development deployment verified on the current host. **Production
deployment has not been performed.** Tailscale Serve is not configured.
**Last updated:** 2026-12-09

> Deployment targets a single XYBERNA host. The API stays on loopback and
> Tailscale Serve is the only exposure path. No managed platform, external load
> balancer or hosted database is used.

## 1. Verified development deployment

On the current host (Tailscale node `100.96.223.54`), the backend runs from a
shell with:

```bash
cd server/lurniqo_server/lurniqo_server_server
export PATH="$PATH:$HOME/.local/state/Dart/install/bin"
SERVERPOD_BIND_ADDRESS=127.0.0.1 \
  nohup dart run bin/main.dart --mode development \
  > /tmp/opencode/lurniqo-server.log 2>&1 &
```

Observed startup output included:

```text
SERVERPOD version: 4.2.0, dart: 3.12.2
runMode: development
applyMigrations: true
Latest database migration already applied.
```

Verified while running:

```bash
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8006/livez   # 200
curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8006/readyz  # 200
```

`ss -ltnp` confirmed the listener is `127.0.0.1:8006` only.

## 2. Production prerequisites

Not yet satisfied:

- [ ] Provision PostgreSQL 16+ on the production host; create a least-privilege
      database/user.
- [ ] Rotate all secrets and place them outside source control.
- [ ] Confirm the production hostname (`xyberna-old-server-pc.tail787f56.ts.net`
      is currently used in `production.yaml`; verify it is the intended host).
- [ ] Register the XyberIdentity client and set `XYBER_IDENTITY_CLIENT_ID`.
- [ ] Decide how Flutter web assets are served.
- [ ] Add a process supervisor (for example systemd) and log destination.
- [ ] Configure and verify Tailscale Serve.
- [ ] Run a backup/restore drill.

## 3. Build

### Server

The server runs from source with the pinned Dart SDK. For a compiled server
artifact, follow the Serverpod 4 deployment guidance for the target platform. The
repository currently verifies `dart run`, not a compiled binary.

### Flutter web

```bash
cd apps/lurniqo_flutter
flutter build web --release \
  --dart-define=LURNIQO_API_URL=https://xyberna-old-server-pc.tail787f56.ts.net/
```

Verified on 2026-12-09 with the default API URL: `✓ Built build/web`.

## 4. Start the API in production

From the server package, with the production configuration selected by
`--mode production`:

```bash
cd server/lurniqo_server/lurniqo_server_server
export PATH="$PATH:$HOME/.local/state/Dart/install/bin"
export XYBER_IDENTITY_CLIENT_ID='<registered-public-client-id>'
SERVERPOD_BIND_ADDRESS=127.0.0.1 \
  dart run bin/main.dart --mode production
```

Production startup will fail if the identity issuer is not HTTPS, and will warn
if the client id is missing. Health endpoints must still answer while identity is
unregistered.

> Do not run the embedded development database in production. Confirm
> `config/production.yaml` points at the real PostgreSQL service and that
> `database.dataPath` is absent.

## 5. Tailscale Serve (required)

Run these **on the production host**, not on a development machine. The command
binds a tailnet HTTPS endpoint and proxies to the loopback API.

Preferred explicit form:

```bash
tailscale serve --bg http://127.0.0.1:8006
```

Equivalent short form accepted by this Tailscale version:

```bash
tailscale serve --bg 8006
```

Expected mapping: `https://<production-host>.<tailnet>.ts.net/` → HTTP
`127.0.0.1:8006`. TLS is terminated by Tailscale.

Verify:

```bash
tailscale serve status
curl -s -o /dev/null -w '%{http_code}\n' \
  https://xyberna-old-server-pc.tail787f56.ts.net/livez
```

Remove the mapping if needed:

```bash
tailscale serve reset
```

> **Current state:** `tailscale serve status` on this host reports
> `No serve config`, and Tailscale Serve has **not** been configured. The
> commands above are documented from `tailscale serve --help`; they have not been
> executed against the production host.

## 6. Process supervision (recommended)

Run the server under systemd or an equivalent supervisor so it restarts after a
host reboot. A unit should:

- run as a non-root service user;
- set `SERVERPOD_BIND_ADDRESS=127.0.0.1`;
- load secrets from a root-owned environment file or secret manager;
- log to journald or a rotated file;
- restart on failure with a bounded backoff;
- depend on PostgreSQL being available.

The unit file is not committed yet because the final host, user and secret path
are not confirmed.

## 7. Exposing Flutter web

Flutter web needs a static origin. Options (decision not recorded):

1. Serve `build/web` from a loopback static server and add a second Tailscale
   Serve path/host mapping.
2. Serve static assets from a small self-hosted process on the same host.
3. Ship native builds first (Android/iOS) and defer web hosting.

Whichever is chosen, add the exact browser origin to `allowedOrigins` in
`config/production.yaml` and rebuild with the matching `LURNIQO_API_URL`.

## 8. Post-deploy verification checklist

- [ ] `curl` `/livez` and `/readyz` over the Tailscale HTTPS URL return 200.
- [ ] `ss -ltnp` shows the API only on `127.0.0.1:8006`.
- [ ] `identity/configuration` returns the expected issuer and client id.
- [ ] A real XyberIdentity login returns a token accepted by `/session/me`.
- [ ] Unauthenticated `/sellerCatalogue/myItems` and `/reviewCatalogue/queue`
      return 401.
- [ ] Public catalogue taxonomy/list work over HTTPS.
- [ ] Logs contain no tokens or secrets.
- [ ] Backup job runs and a restore has been tested.
- [ ] Secrets are rotated and not present in the repository.

## 9. Rollback

1. Stop the service.
2. Restore the previous application revision.
3. Apply the matching migration state; Serverpod will refuse an unknown future
   migration. Do not downgrade by editing the database by hand.
4. Restore from the last verified backup if a migration was destructive.
5. Re-run health and authorization probes.

No production rollback has been rehearsed. Record one before launch.
