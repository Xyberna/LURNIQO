# LURNIQO

**Learn. Prepare. Excel.**  
An educational marketplace and learning ecosystem by **XYBERNA**.

LURNIQO is being engineered as a cross-platform education product for students, parents/guardians, teachers, independent educators and educational content creators. It brings educational resources, creator publishing, commerce and assessment tools into one secure platform.

> **Project status:** Architecture and implementation brief. This repository documentation does not imply that any feature, integration, deployment, security review or production approval is already complete. Update the status table as work is implemented and verified.

## Product goals

- Help learners discover and use relevant educational resources.
- Enable approved educators and sellers to publish original or properly licensed content.
- Support real orders, payments, entitlements, refunds, commissions and seller payouts.
- Provide practice tests, results and learning progress.
- Protect student data and provide age-appropriate experiences.
- Deliver a consistent experience across Android, iOS, web and, where justified, desktop.

## Technology direction

The product is intended to use **Dart and Flutter across the application stack**.

| Layer | Preferred technology | Responsibility |
|---|---|---|
| Android, iOS, web, optional desktop | Flutter / Dart | Shared application UI and client logic |
| Backend | Serverpod (Dart) | Typed API, business services and server-side authorization |
| Database | PostgreSQL | Transactional and relational data |
| File storage | Private S3-compatible object storage | Resource originals, previews and generated files |
| Cache / jobs | Add only when justified; Redis or a managed queue where appropriate | Caching and asynchronous work |
| API contract | Serverpod-generated client and typed models | Shared, versioned client/server contract |
| Tests | `flutter_test`, Dart `test`, integration tests | Unit, integration and end-to-end verification |
| CI | GitHub Actions or equivalent | Formatting, analysis, tests and build checks |

### Architecture note: Flutter Web and SEO

Flutter Web is appropriate for a unified authenticated application and responsive marketplace experience. It is not equivalent to an SEO-first server-rendered web framework for public catalogue pages. Before launch, validate indexing, metadata, structured data, canonical URLs, social previews and Core Web Vitals. If search-engine discovery of public product pages is a critical acquisition channel, consider a small server-rendered public catalogue layer while retaining Flutter for authenticated and transactional experiences. Do not silently add a second frontend stack: document and approve that decision first.

## Repository layout

The exact layout must be reconciled with the existing repository before files are moved or overwritten. A suggested monorepo is:

```text
lurniqo/
├── apps/
│   └── lurniqo_flutter/       # Flutter app: Android, iOS, web, optional desktop
├── server/
│   └── lurniqo_server/        # Dart / Serverpod backend
├── packages/
│   └── lurniqo_shared/        # Shared Dart domain types only when appropriate
├── docs/
│   ├── architecture/
│   ├── decisions/
│   ├── security/
│   ├── operations/
│   └── product/
├── infra/
│   ├── docker/
│   └── deployment/
├── .github/workflows/
├── README.md
├── LICENSE.md
└── OPENCODE_PROMPT.md
```

Do not force this structure onto an existing codebase. Inspect first, preserve working code and record architectural decisions.

## Core product domains

1. **Identity and access:** accounts, profiles, sessions, roles, permissions, guardian relationships and consent records.
2. **Educational taxonomy:** boards (CBSE, ICSE, ISC), qualifications, classes, streams, subjects, academic years, syllabus versions, chapters and topics.
3. **Catalogue and content:** resources, versions, files, previews, licences, declarations, submissions and moderation.
4. **Marketplace:** sellers, products, bundles, prices, discounts, carts, orders and reviews.
5. **Financial operations:** payment attempts, provider events, refunds, commission calculations, double-entry ledger, seller liabilities and payout records.
6. **Entitlements and delivery:** purchase/subscription entitlements, private downloads and short-lived signed URLs.
7. **Learning:** tests, question banks, attempts, responses, grading, results and progress.
8. **Subscriptions:** plans, billing events, renewals, cancellation and entitlements.
9. **Operations:** notifications, support tickets, analytics, audit logs and administration.

A **resource** is educational content. A **product** is a commercial offer. Keep them separate so a resource can be sold individually, included in a bundle, offered free or included in a subscription without duplicating content.

## Security and privacy baseline

- Enforce authorization on the server for every protected operation; never trust hidden buttons or client-supplied role values.
- Use established authentication/session mechanisms supported by the selected Serverpod version. Store secrets outside source control.
- Use parameterized database operations and validated typed inputs.
- Apply rate limits to authentication, recovery, uploads, checkout and other abuse-prone endpoints.
- Keep private files in private buckets. Authorize each download and issue short-lived signed URLs only after checking entitlement.
- Validate uploads by content signature, size and allowed type; quarantine and scan files before publication.
- Verify payment-provider webhook signatures and reconcile provider state server-side. Idempotently process events.
- Use integer paise or fixed-precision decimal values for money; never use floating-point arithmetic for financial calculations.
- Keep financial events auditable and use reversing ledger entries instead of editing posted entries.
- Minimise student data, make profiles private by default and implement guardian/consent workflows after legal review.
- Do not expose test answer keys before the configured reveal stage.
- Maintain audit logs for privileged actions, moderation decisions, role changes, refunds and payouts.
- Obtain qualified Indian legal, tax, child-safety and payment-provider review before commercial operation.

## Local development

Prerequisites (install supported stable versions and record the exact versions used by the project):

- Flutter SDK and Dart SDK compatible with the selected Flutter release.
- PostgreSQL.
- Docker/Compose if used by the local development setup.
- Serverpod CLI compatible with the backend dependency version.
- Git.

Typical Flutter checks:

```bash
flutter --version
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
```

Typical Serverpod/Dart checks (adjust to the actual generated project and pinned CLI):

```bash
dart pub get
dart format --output=none --set-exit-if-changed .
dart analyze
dart test
```

Database startup, migration and server commands must be documented from the actual generated Serverpod project. Do not invent commands or claim they work without running them. Add a `.env.example` containing variable names and safe example placeholders only; never commit real credentials.

## Configuration

Document each required setting in `docs/operations/environment.md`. Expected categories include:

- PostgreSQL connection settings.
- Server public/internal URLs.
- Authentication/session secrets.
- Object storage endpoint, bucket and credentials.
- Email provider settings.
- Payment provider keys and webhook secrets (sandbox and production kept separate).
- Observability endpoint and DSN.
- Allowed origins / web deployment URLs.

Fail fast at startup when required production configuration is missing. Never use production credentials in local tests.

## Quality gates

A feature is not complete because a screen exists. It is complete only when its acceptance criteria, backend rules, database changes, tests, failure handling and documentation are implemented and verified.

Minimum gates:

- Formatting and static analysis pass.
- Unit and integration tests pass.
- Authorization tests include negative cases.
- Migrations apply to a clean database and upgrade an existing test database.
- Critical purchase, refund, entitlement and payout workflows are idempotent and tested.
- No unresolved critical/high security findings before production.
- Backup restoration is tested.
- Accessibility, responsive layouts and supported-device tests pass.
- Operational dashboards, alerts and runbooks exist.

## Delivery status

Keep this table truthful and update it only with evidence from the repository and executed tests.

| Area | Status |
|---|---|
| Requirements and architecture | Specified; validate against stakeholder decisions |
| Flutter client | Not verified |
| Dart backend | Not verified |
| PostgreSQL schema/migrations | Not verified |
| Authentication and RBAC | Not verified |
| Marketplace and payments | Not verified |
| Learning engine | Not verified |
| Android release | Not verified |
| Web release and SEO | Not verified |
| Security assessment | Not verified |
| Production deployment | Not verified |

## Documentation map

- `LICENSE.md` — proposed proprietary licence template; complete the legal owner details before distribution.
- `OPENCODE_PROMPT.md` — staged engineering instructions for OpenCode.
- `docs/` — architecture decisions, data model, API, security, testing and operational runbooks (create and maintain these as implementation proceeds).

## Contribution and change control

- Start by reading the existing code, issue history and documentation.
- Work in small, reviewable changes.
- Do not overwrite existing work without understanding it.
- Add or update tests with every behaviour change.
- Use database migrations; do not manually alter shared or production databases.
- Keep secrets, personal data and real payment details out of fixtures, logs and commits.
- Record material architectural decisions in `docs/decisions/`.
- Do not mark a task complete until the relevant checks have been run and their results recorded.

## Legal and commercial note

LURNIQO must only distribute content for which it has the necessary rights. Public availability of a textbook, guide, question paper or other educational material does not itself grant commercial redistribution rights. Payment aggregation, seller settlement, GST, consumer protection, privacy and child-safety obligations require qualified review for the actual business model and applicable commencement dates.

---

**LURNIQO — Learn. Prepare. Excel.**  
A XYBERNA product.
