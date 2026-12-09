# Threat Model

**Scope:** Current implementation through Stage 3 (identity foundation and
catalogue metadata). Marketplace, payments, file storage and learning domains
are not implemented and are modelled only as future surfaces.
**Method:** Asset/actor enumeration, trust boundaries, STRIDE-style threats and
current controls. This is a living document, not a certification.
**Last updated:** 2026-12-09

## 1. Assets

- XyberIdentity access/refresh tokens and signing keys.
- Local user profiles, verified email and role assignments.
- Catalogue content, drafts, review notes and version history.
- Audit records.
- Database credentials and service secret.
- Future: orders, payment events, refunds, ledger, payouts, entitlements,
  student learning data.

## 2. Actors

| Actor | Trust |
|---|---|
| Anonymous tailnet user | Untrusted; public read only |
| Authenticated learner | Untrusted client; server-side scopes |
| Seller/contributor | Untrusted client; own-resource only |
| Reviewer/moderator | Privileged; explicit scopes |
| Administrator | Highly privileged |
| XyberIdentity | Trusted identity provider (network-private) |
| Operator | Trusted infrastructure access |
| Attacker on tailnet / compromised device | Adversarial |

## 3. Trust boundaries

```text
client ──HTTPS/tailnet──▶ Tailscale Serve ──loopback──▶ Serverpod ──▶ PostgreSQL
                                                   │
                                                   └──HTTPS/tailnet──▶ XyberIdentity
```

1. **Client → API:** all input untrusted; bearer token may be forged, replayed or
   stolen.
2. **API → database:** parameterised queries; application validates all input.
3. **API → identity provider:** discovery/JWKS fetched over HTTPS on the tailnet;
   responses are parsed defensively.
4. **Operator → host:** filesystem and secret access; out of application scope
   but relevant to deployment.

## 4. Threats and controls

### Spoofing

| Threat | Control | Status |
|---|---|---|
| Forged token | RS256 signature verified against JWKS; `none`/HMAC rejected; `crit` rejected | Implemented |
| Token for another audience | `aud` must contain the configured client id | Implemented |
| Wrong issuer | Exact issuer match against configured issuer and discovery issuer | Implemented |
| Algorithm confusion | Only RS256; key type/use filtered | Implemented |
| Role spoofing via client claims | Roles/permissions come only from the local DB and source catalogue | Implemented |
| Client id guessing | Protected endpoints require a token with matching audience; unregistered clients fail | Implemented (registration blocked) |

### Tampering

| Threat | Control | Status |
|---|---|---|
| SQL injection | Serverpod typed query builder; escaped `ILIKE` wildcards | Implemented |
| Editing another owner's item | Ownership checked against authenticated user id | Implemented |
| Self-approving content | Seller endpoints expose no review decisions; reviewer scopes required | Implemented |
| Mutating history | Immutable version snapshots; append-only audit log | Implemented |
| Forged status/price/owner in input | Server ignores client status/owner/version; validates price/currency | Implemented |
| Provider metadata poisoning | HTTPS required outside tests; discovery issuer must match | Implemented |

### Repudiation

| Threat | Control | Status |
|---|---|---|
| Denying a privileged action | Audit log for profile/role/catalogue actions | Implemented |
| Audit write failure hidden | Failure logged at error level; authorization still enforced | Implemented |
| No request correlation | Serverpod session logs exist | Partial; structured correlation IDs not standardised |

### Information disclosure

| Threat | Control | Status |
|---|---|---|
| Public sees drafts | Public queries hard-filter `status = published`; unpublished detail returns `null` | Implemented |
| Owner enumeration | Another owner's item returns `not_found` | Implemented |
| Token leakage in logs | Handler logs only an error code; audit stores no tokens | Implemented |
| Secrets in source | `passwords.yaml` git-ignored; no secrets in Dart source | Partial; scaffold secrets must be rotated |
| Identity provider exposed publicly | Provider is tailnet-private and not proxied by LURNIQO | Operational |
| Verbose errors to clients | Typed codes/messages; unexpected auth failures fail closed | Implemented |
| Student data over-collection | Only verified email/name stored; profiles private by default | Partial; guardian/consent workflows pending |

### Denial of service

| Threat | Control | Status |
|---|---|---|
| Token flooding / CPU exhaustion | Token length cap (16 KiB), RS256 only, cached JWKS | Implemented |
| Unbounded catalogue page | `limit` clamped to 50; offset normalised | Implemented |
| Wildcard search abuse | `%`, `_`, `\` escaped | Implemented |
| Request body flooding | `maxRequestSize: 1 MiB` | Implemented |
| Rate limiting / brute force | None at application layer | **Gap** |
| Provider outage | JWKS/discovery failures fail closed; cached keys used until TTL | Implemented |

### Elevation of privilege

| Threat | Control | Status |
|---|---|---|
| Stale DB role invents permissions | Source catalogue is authoritative; unknown codes ignored | Implemented |
| Default role escalation | Missing role self-heals to least-privileged `student` | Implemented |
| Disabled account keeps access | Profile status checked on every authentication; non-active rejected | Implemented |
| Role self-assignment | No client-facing role assignment endpoint; would require `user.role.assign` | Implemented (endpoint absent) |
| Reviewer scope missing | Every review operation calls `requirePermission` | Implemented |

## 5. Residual risks

| Risk | Severity | Treatment |
|---|---|---|
| No rate limiting / abuse controls | High before exposure | Add proxy or Serverpod rate limits |
| No revocation/introspection yet | Medium | Short token lifetime; wire introspection when credentials exist |
| In-memory token on client; no secure persistence | Medium | Implement platform secure storage with login flow |
| **Web token storage XSS risk (localStorage / JS-readable storage)** | High for web auth | **Web login remains disabled** until a secure XyberIdentity web design is approved. Current app token store is in-memory only; never add `localStorage`/`sessionStorage` token persistence. Prefer httpOnly secure cookies or an equivalent server-mediated flow after threat review. |
| No private file pipeline or malware scanning | High before uploads | Do not accept content files until built |
| Scaffold secrets | High | Rotate and move to a secret manager |
| Single host, no HA | Medium | Accept for initial deployment; document restore |
| No tested backup restore | High before production | Run and record a restore drill |
| Browser login CORS gap | Medium | Native PKCE first; decide web exchange architecture |
| No WAF / IDS | Medium | Tailscale restricts exposure; add monitoring |

## 6. Out of scope (not implemented)

Payment webhook forgery, ledger tampering, payout fraud, entitlement bypass and
answer-key disclosure are out of scope **because those features do not exist**.
They must be threat-modelled before implementation. Do not treat their absence
from this document as evidence they are safe.

## 7. Security review checklist before production

- [ ] Rotate all scaffold secrets; store outside the repository.
- [ ] Register XyberIdentity client and verify login end to end.
- [ ] Add rate limits to auth-adjacent and public endpoints.
- [ ] Provision production PostgreSQL with least-privilege credentials.
- [ ] Configure Tailscale Serve and verify the API is not otherwise reachable.
- [ ] Add dependency and container/image scanning where applicable.
- [ ] Add error monitoring and alerting.
- [ ] Execute and record a backup/restore drill.
- [ ] Complete privacy/child-safety legal review.
- [ ] Re-run the full test and negative-authorization suites.
