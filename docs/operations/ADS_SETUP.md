# Advertising Setup

**Status:** **Not implemented and deliberately deferred.**
**Last updated:** 2026-12-09

## 1. Decision

The LURNIQO brief permits an advertising adapter but also requires that the
product use **no third-party hosted APIs/services** and run solely on XYBERNA
infrastructure. Google Mobile Ads (AdMob) is a third-party hosted service and
would introduce external data processing, consent obligations and a non-self-hosted
dependency.

Therefore:

- No advertising SDK is added to `pubspec.yaml`.
- No Android App ID, iOS App ID or ad-unit ID is configured.
- No ads are requested, rendered or simulated.
- `docs/operations/ADS_SETUP.md` exists because the brief requires it, not
  because an integration exists.

## 2. What a future decision must cover

Before any advertising is implemented, record an ADR that resolves the conflict
between the self-hosted-only constraint and any ad provider. If a provider is
approved, the implementation must document:

1. **Provider and plugin version** verified against official documentation on a
   stated date.
2. **Platform identifiers**:
   - Android App ID in `AndroidManifest.xml` metadata (contains `~`);
   - iOS App ID in `Info.plist` (`GADApplicationIdentifier`);
   - test ad-unit IDs kept separate from production IDs.
3. **Consent and policy**:
   - age-appropriate treatment for minors;
   - consent flow and privacy notice;
   - no personalised ads to children;
   - data-sharing disclosure.
4. **Failure handling**: no ad must break the learning experience; no fake or
   placeholder "success" in tests.
5. **Production replacement checklist**: replace all test IDs, verify manifest
   metadata, test on a release build and record results.

## 3. Current identifiers

| Identifier | Value |
|---|---|
| Android App ID | Not configured |
| iOS App ID | Not configured |
| Ad unit IDs | None |
| Test device IDs | None |

Do not add placeholder or invented IDs. Do not claim an ad integration works
without a verified build and runtime test.

## 4. Product guidance

- Educational content and paid entitlements must remain usable without ads.
- Ads must never cover assessment content, answer keys or purchase flows.
- Any ad implementation must be removable and feature-flagged.
- Advertising must not be introduced into a child-directed experience without
  legal review.

## 5. Official references

No official provider documentation has been reviewed for this repository yet
because the integration is deferred. When a provider is approved, record the
exact URLs and the date checked here. Do not fabricate references.
