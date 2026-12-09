# Test Strategy

**Status:** Implemented for the foundation and catalogue metadata. Later domains
have no tests because they do not exist.
**Last verified:** 2026-12-09
**Last updated:** 2026-12-09

## 1. Principles

- Test behaviour, not screenshots of screens.
- Every authorization rule needs an allowed **and** a denied case.
- Every lifecycle transition needs a valid and an invalid path.
- Tests must not depend on external providers or the internet.
- Integration tests use an ephemeral embedded PostgreSQL managed by Serverpod.
- Never fabricate passing tests, payment success or production readiness.

## 2. Test layers

| Layer | Tool | Location | Scope |
|---|---|---|---|
| Unit | `dart test` | `server/.../test/access`, `test/identity` | Permission maps, token verification |
| Integration | `dart test` + `serverpod_test` | `server/.../test/integration` | Real PostgreSQL, profiles, catalogue, auth handler |
| Widget | `flutter_test` | `apps/lurniqo_flutter/test` | Config, shell, catalogue UI, PKCE encoding |
| Manual/live | `curl` | documented probes | Health, public API, fail-closed auth |
| Build | `flutter build web --release` | CI/local | Web compilation |

## 3. Verified test inventory

### Server — 45 passing

| File | Tests | Coverage |
|---|---|---|
| `test/access/permissions_test.dart` | 9 | Role→permission mapping, learner/guardian sets, super-admin completeness, immutability |
| `test/identity/token_verifier_test.dart` | 12 | RS256 signature, issuer, audience, expiry, skew, algorithm rejection, missing claims, malformed tokens |
| `test/integration/catalogue_test.dart` | 14 | Taxonomy, create/snapshot/audit, incompatibility, public visibility, full lifecycle, changes/edit/resubmit, reject, owner isolation, fail-closed auth, wildcard escaping, pagination, filters, owner listing, not-found |
| `test/integration/profile_service_test.dart` | 10 | Profile creation/refresh, disabled rejection, role defaulting, explicit roles, auth-handler mapping and failure |

### Flutter — 23 passing

| File | Tests | Coverage |
|---|---|---|
| `test/app_config_test.dart` | 5 | Absolute URL validation, trailing slash, path preservation, scheme rejection |
| `test/app_shell_test.dart` | 4 | Navigation shell, identity state, sign-out clears token |
| `test/catalogue_screen_test.dart` | 7 | Published items, honest empty state, filters, pagination, error state, detail navigation, taxonomy labels |
| `test/pkce_test.dart` | 7 | PKCE verifier/challenge generation and encoding |

## 4. Commands (verified)

```bash
# Server
cd server/lurniqo_server/lurniqo_server_server
export PATH="$PATH:$HOME/.local/state/Dart/install/bin"
dart analyze
dart format --output=none --set-exit-if-changed .
dart test

# Flutter
cd apps/lurniqo_flutter
flutter analyze
dart format --output=none --set-exit-if-changed lib test
flutter test
flutter build web --release
```

Latest results:

- Server: `No issues found!`; 42 files formatted, 0 changed; **45 tests passed**.
- Flutter: `No issues found!`; 27 files formatted, 0 changed; **23 tests passed**;
  web release build succeeded.

## 5. Integration test mechanics

- `withServerpod` starts an ephemeral PostgreSQL database per suite.
- `config/test.yaml` sets `database.dataPath` and `httpAdapter: io`; no Docker is
  required on this host.
- Authentication is simulated with
  `sessionBuilder.copyWith(authentication: AuthenticationOverride.authenticationInfo(...))`.
- Auth failures surface as `ServerpodUnauthenticatedException` or
  `ServerpodInsufficientAccessException`.
- Tests create their own roles/items; they must not depend on seed data from
  development.

## 6. Negative authorization checklist

Covered today:

- [x] Unauthenticated owner endpoint → 401
- [x] Unauthenticated review endpoint → 401
- [x] Authenticated caller without review permission → denied
- [x] Owner cannot read/modify another owner's item
- [x] Public caller cannot see drafts or unpublished items
- [x] Reviewer actions require submitted status
- [x] Invalid taxonomy and lifecycle transitions rejected
- [x] Wildcard search cannot widen results
- [x] Disabled local account rejected during authentication
- [x] Invalid/expired/forged token rejected

Not yet covered:

- [ ] Rate-limit behaviour (not implemented)
- [ ] Token revocation/introspection (not implemented)
- [ ] Private file authorization (not implemented)
- [ ] Marketplace/order/payment/entitlement idempotency (not implemented)
- [ ] End-to-end login against a real registered client

## 7. Manual live probes

```bash
curl -s -o /dev/null -w 'livez=%{http_code}\n'  http://127.0.0.1:8006/livez
curl -s -o /dev/null -w 'readyz=%{http_code}\n' http://127.0.0.1:8006/readyz
curl -s http://127.0.0.1:8006/catalogue/taxonomy \
  -H 'Content-Type: application/json' -d '{}'
curl -s http://127.0.0.1:8006/catalogue/list \
  -H 'Content-Type: application/json' -d '{"query":{"limit":5}}'
curl -s -o /dev/null -w '%{http_code}\n' \
  http://127.0.0.1:8006/sellerCatalogue/myItems \
  -H 'Content-Type: application/json' -d '{}'          # expect 401
curl -s -o /dev/null -w '%{http_code}\n' \
  http://127.0.0.1:8006/reviewCatalogue/queue \
  -H 'Content-Type: application/json' -d '{}'          # expect 401
```

## 8. Gaps and next tests

1. End-to-end XyberIdentity login with a registered client, including expiry and
   revocation.
2. Rate limiting and abuse tests once implemented.
3. Upload validation/quarantine tests once storage exists.
4. Performance baseline for catalogue search with realistic row counts.
5. Accessibility and responsive-device widget tests.
6. Migration upgrade test from the previous schema to the next, on a populated
   database.
7. Backup/restore acceptance test (see operations guide).

## 9. CI (not configured)

A root CI workflow should run, at minimum:

1. `dart format --set-exit-if-changed`
2. `dart analyze`
3. server `dart test`
4. Flutter `flutter analyze`, `flutter test`
5. `flutter build web --release`
6. dependency audit / secret scan

No CI result is claimed because no root workflow exists yet.
