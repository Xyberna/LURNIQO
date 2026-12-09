# Privacy

**Status:** Baseline engineering notes. **Not** a legal privacy policy. Qualified
Indian legal and child-safety review is required before commercial operation.
**Last updated:** 2026-12-09

## 1. Principles

- Minimise personal data collected.
- Profiles are private by default.
- Do not log tokens, passwords, payment secrets or unnecessary student data.
- Separate educational content from commercial records.
- Provide guardian and consent workflows for minors after legal review.
- Define retention and deletion before launch.

## 2. Data currently stored

| Data | Table | Source | Purpose | Notes |
|---|---|---|---|---|
| XyberIdentity subject | `app_users.xyberSubject` | Verified token `sub` | Stable account link | Not a display identifier |
| Email | `app_users.email` | Verified `email` claim only | Account communication (future) | Unverified claims are not persisted |
| Display name | `app_users.displayName` | `name` / `preferred_username` | UI display | Truncated to 200 chars |
| Account status | `app_users.status` | Application | Access control | `active`/`disabled`/`pending_deletion` |
| Last seen | `app_users.lastSeenAt` | Application | Operational | Written at most every 5 minutes |
| Role assignments | `app_user_roles` | Server workflows | Authorization | Admin id in `grantedBy` |
| Catalogue metadata | `catalogue_items` | Authors | Marketplace listing | May include author-chosen text |
| Audit events | `audit_logs` | Application | Security accountability | JSON metadata; no tokens/payloads |
| Request/session logs | `serverpod_session_log` | Serverpod | Operations/security | Review retention and access |

No passwords, credential hashes, payment details, government identifiers or
precise location are stored.

## 3. Identity provider data

XyberIdentity is the sole identity source. LURNIQO relies on the verified `sub`
and, when the provider marks it verified, `email`. LURNIQO does not receive or
store provider passwords. Token revocation and refresh semantics belong to the
provider; LURNIQO currently validates access tokens until expiry.

## 4. Data minimisation decisions

- Only provider-verified email is persisted; unverified email claims are dropped.
- The raw provider subject is stored only as the account link; sessions and API
  responses use the local UUID.
- Audit metadata is short and non-sensitive.
- Public catalogue responses exclude owner user ids and review internals (the
  current model returns only published item fields).
- No analytics or advertising SDK is integrated.

## 5. Minors and guardians

The `parent` role includes learner permissions plus guardian read/consent
permissions, but the guardian relationship and consent records are **not yet
implemented**. Before offering the product to minors, implement:

1. verifiable guardian relationship and consent;
2. age-appropriate defaults and notices;
3. restricted profiling/advertising;
4. data-subject access, correction and deletion;
5. retention limits;
6. documented escalation for child-safety concerns.

## 6. Retention and deletion (proposed, not implemented)

| Data | Proposed retention |
|---|---|
| Active profile | Until account deletion |
| Disabled/deleted profile | Anonymise or delete after a defined grace period |
| Audit log | Security retention period required by policy/law |
| Session logs | Short operational window; avoid indefinite retention |
| Catalogue versions | Retain while the item exists or as required for disputes |

Deletion must not silently destroy financial records once commerce exists;
financial retention obligations must be defined by qualified advisers.

## 7. Access and disclosure

- Application access is role-based; support/admin access must be least-privilege
  and audited.
- No third-party analytics, advertising or storage processor is configured.
- Tailscale restricts network exposure; it is not a substitute for application
  authorization.
- Legal requests and breach notification procedures are not yet documented.

## 8. Client-side data

- The Flutter client holds the bearer token in memory only. It is not persisted
  or logged.
- Secure storage, sign-out clearing and token refresh must be completed with the
  login flow.
- Flutter Web tokens must not be placed in JavaScript-readable storage once web
  login is enabled; evaluate Serverpod's `authCookie` option and the provider's
  CORS posture.

## 9. User-facing requirements before launch

- A plain-language privacy notice.
- A lawful basis and consent flow (especially for minors).
- Contact route for privacy requests.
- Documented retention and deletion behaviour.
- Cookie/tracking disclosure if any is introduced.

## 10. Open questions

1. Which entity is the data fiduciary/controller, and what is the registered
   address?
2. What is the minimum age policy and verification method?
3. What retention periods apply to audit and financial records?
4. Will any self-hosted analytics be introduced, and on what legal basis?
5. How will guardian consent be evidenced and revoked?
