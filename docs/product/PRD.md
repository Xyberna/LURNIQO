# Product Requirements Document (PRD)

**Product:** LURNIQO — *Learn. Prepare. Excel.*
**Owner:** XYBERNA
**Status:** Working draft derived from `OPENCODE_PROMPT.md`.
**Last updated:** 2026-12-09

> This PRD describes the intended product. Implementation status is tracked in
> the [delivery status](../../README.md#delivery-status). A requirement is not
> complete until its backend rules, database changes, tests, failure handling and
> documentation are verified.

## 1. Vision

LURNIQO is a cross-platform educational marketplace and learning ecosystem for
students, parents/guardians, teachers, independent educators and content
creators. It combines discovery, publishing, commerce, assessment and learning
progress in one secure platform operated by XYBERNA.

## 2. Target users

| Persona | Primary needs |
|---|---|
| Student | Discover class-appropriate material, purchase or subscribe, practise, track progress |
| Parent/guardian | Supervise a minor's account, consent, view purchases and progress |
| Independent educator / creator | Author original or licensed resources, submit for review, sell |
| Seller | Manage catalogue, prices, orders, payouts and liabilities |
| Reviewer / moderator | Review content, copyright and policy, publish or reject with reasons |
| Support | Resolve account and order issues without seeing unnecessary student data |
| Administrator | Operate the platform, manage roles, reconcile finance, audit |

## 3. Product principles

1. **Educational content is separate from commercial offers.** A *resource* can
   be sold individually, bundled, free or included in a subscription without
   duplicating content.
2. **Server-side enforcement.** Every protected operation is authorised on the
   server; client UI gating is convenience only.
3. **Honest state.** The product never fabricates payment success, identity
   login, content review or deployment readiness.
4. **Privacy by default.** Minimise student data, keep profiles private and add
   guardian/consent workflows after legal review.
5. **Self-hosted only.** No hosted identity, storage, payment or ad providers;
   the service runs on XYBERNA infrastructure exposed through Tailscale.
6. **Money is exact.** Integer paise; no floating-point financial arithmetic.

## 4. Domain model

| Domain | Responsibility | Status |
|---|---|---|
| Identity and access | Accounts, profiles, sessions, roles, permissions, guardian links, consent | Foundation implemented; provider registration blocked |
| Educational taxonomy | Boards, qualifications, classes, streams, subjects, academic years, syllabus versions, chapters, topics | Versioned in source and exposed through catalogue |
| Catalogue and content | Resources, versions, files, previews, licences, declarations, submissions, moderation | Metadata/lifecycle implemented; private files not implemented |
| Marketplace | Sellers, products, bundles, prices, discounts, carts, orders, reviews | Not implemented |
| Financial operations | Payment attempts, provider events, refunds, commission, ledger, liabilities, payouts | Not implemented; provider deferred by self-hosted constraint |
| Entitlements and delivery | Purchase/subscription entitlements, private downloads, short-lived URLs | Not implemented |
| Learning | Tests, question banks, attempts, responses, grading, results, progress | Not implemented |
| Subscriptions | Plans, billing events, renewals, cancellation, entitlements | Not implemented |
| Operations | Notifications, support, analytics, audit logs, administration | Audit log implemented; the rest not implemented |

## 5. Functional requirements by stage

### Stage 2 — Foundation (implemented, identity blocked)

- FR-2.1 Flutter shell with responsive routing across Android, iOS and web.
- FR-2.2 Backend health and readiness endpoints.
- FR-2.3 XyberIdentity as the only identity source; no local password auth.
- FR-2.4 Verified-token validation, local profile mapping, session lifecycle.
- FR-2.5 Server-side RBAC from a versioned role catalogue.
- FR-2.6 Migration and authorization tests, including negative cases.
- FR-2.7 Shared design tokens and accessible form components.

Acceptance: protected endpoints return `401` without a valid token; roles map to
permissions in source; tests cover allowed and denied paths.

### Stage 3 — Catalogue (metadata complete, storage incomplete)

- FR-3.1 Board, qualification, class, stream, subject, syllabus taxonomy.
- FR-3.2 Resource metadata and immutable version snapshots.
- FR-3.3 Private upload, validation, quarantine and authorised preview/download.
- FR-3.4 Search, filtering and pagination.
- FR-3.5 Catalogue tests and performance baseline.
- FR-3.6 Seller authoring and reviewer moderation flows.

Acceptance: public callers see only published items; owners see only their own
items; reviewers require explicit permissions; invalid taxonomy is rejected;
search wildcards are escaped; pagination is bounded.

### Stage 4 — Marketplace (not started)

Products, bundles, carts, orders, discounts, reviews, seller onboarding and KYC
state. Acceptance requires idempotent order creation and tested authorization.

### Stage 5 — Commerce and finance (not started)

Payment attempts, provider webhook verification, refunds, commission, a
double-entry ledger, seller liabilities and payouts. **Blocked by the self-hosted
constraint until a self-hosted or locally operated payment path is approved.**
No payment success may be simulated.

### Stage 6 — Entitlements and delivery (not started)

Entitlements derived from paid orders/subscriptions; private downloads only after
server-side entitlement checks; short-lived signed URLs.

### Stage 7 — Learning (not started)

Question banks, attempts, responses, grading, results and progress. Answer keys
must not be exposed before the configured reveal stage.

### Stage 8 — Subscriptions (not started)

Plans, renewals, cancellation, billing events and entitlement effects.

### Stage 9 — Operations and release (not started)

Notifications, support, analytics, administration, rate limiting, backups,
observability, incident runbooks, accessibility and release hardening.

## 6. Non-functional requirements

- **Security:** server-side authorization, parameterised queries, validated
  input, rate limits on abuse-prone endpoints, no secrets in source.
- **Privacy:** data minimisation, private-by-default profiles, guardian consent,
  retention and deletion policy after legal review.
- **Reliability:** health/readiness checks, encrypted backups, tested restore,
  reviewed migrations and rollback plans.
- **Performance:** bounded queries, indexed filters, typed pagination; measure
  before adding cache or extra services.
- **Accessibility:** keyboard/screen-reader support, contrast, responsive layout.
- **Observability:** structured logs with correlation IDs; never log tokens,
  passwords, payment secrets or unnecessary student data.
- **Compliance:** qualified Indian legal, tax, child-safety and payment review
  before commercial operation.

## 7. Out of scope / explicitly deferred

- Third-party hosted identity, storage, payments, advertising or analytics.
- Kubernetes, Kafka, Elasticsearch or microservices without measured need.
- Simulated payment success, fabricated test results or claimed production
  readiness.
- Local password authentication.

## 8. Open decisions

1. XyberIdentity client registration metadata and redirect URI scheme.
2. Native-first vs web-first login given the provider's missing CORS.
3. Self-hosted payment mechanism compatible with the no-external-services rule.
4. Whether public catalogue pages need a server-rendered layer for SEO.
5. Production host, PostgreSQL topology and secret storage.
6. Content licensing and copyright review workflow.
