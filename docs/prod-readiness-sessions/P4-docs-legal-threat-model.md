You are implementing Phase A (P0) production readiness for Yugma Dukaan — documentation stream.
Branch off from main into a worktree: feat/prod-readiness-A4-docs

CONTEXT:
- C:\Alok\Business Projects\Almira-Project\CLAUDE.md
- C:\Users\alokt\.claude\plans\staged-zooming-trinket.md — §3 gates A8, A10
- C:\Alok\Business Projects\Almira-Project\docs\architecture-source-of-truth.md §12 (Security & compliance)
- C:\Alok\Business Projects\Almira-Project\docs\legal\dpdp-consent-notice-v0.1.md
- C:\Alok\Business Projects\Almira-Project\docs\legal\privacy-policy-v0.1.md
- C:\Alok\Business Projects\Almira-Project\docs\legal\shopkeeper-play-store-listing-v0.2.md

MODEL: Opus 4.7

AUTONOMY INSTRUCTION: Implement autonomously. For security threat model, run:
codex exec "Review this STRIDE threat model for a Firebase multi-tenant mobile commerce app..."
to validate your threat analysis before writing. Don't guess on security posture.

=== GATE A8: Legal + Play Store metadata ===

Work (read the docs before editing — these are real legal documents):
1. Read docs/legal/privacy-policy-v0.1.md in full
2. Fill placeholders with the following values (approved by project owner):
   - Effective date: 2026-05-06 (today — v0.1 ships pending Phase B lawyer review)
   - Registered address: [Leave as "[Yugma Labs registered address — to be filled by founder]"]
   - Contact email: data-privacy@yugmalabs.ai
   - Website: https://yugmalabs.ai
   - Lawyer review status: "v0.1 — pending formal legal review before Phase B play store open beta"
   - Privacy policy hosted at: https://sunil-trading-company.yugmalabs.ai/privacy (once A5 marketing routes land)

3. Read docs/legal/shopkeeper-play-store-listing-v0.2.md in full
4. Fill these fields:
   - Support email: support@yugmalabs.ai
   - Website: https://yugmalabs.ai
   - Privacy policy URL: https://sunil-trading-company.yugmalabs.ai/privacy
   - Reviewer access: "App requires Google Sign-In with a pre-approved operator account. Demo credentials: [REDACTED — to be provided separately to Play reviewer via Play Console reviewer instructions field. Do not commit credentials to git.]"
   - Data Safety answers: populate from dpdp-consent-notice-v0.1.md §Data Safety Form (lines 78-94) — the table is already filled, just copy to the listing doc in a Play-Console-compatible format
   - Screenshots placeholder: "To be captured from prod-seeded data after A6 completes"
   - App icon: "Yugma Dukaan Ops — oxblood #7B1F1F background, brass 'य' Tiro Devanagari lettermark — to be produced by designer"
   - Feature graphic: "1024×500 — Workshop Almanac aesthetic — to be produced by designer"

5. Add a [PENDING] section at bottom of shopkeeper-play-store-listing-v0.2.md listing what still needs human action before Play submission.

Commit A8: "docs(A8): fill legal + Play Store listing metadata — data-privacy contact, privacy URL, Data Safety"

=== GATE A10: Threat model (STRIDE-by-asset) ===

Before writing, run:
codex exec "I'm writing a STRIDE threat model for Yugma Dukaan — a Firebase multi-tenant mobile commerce platform for wedding furniture in India. Assets: Firebase Auth tokens (anon + phone + Google), Firestore per-shop data (scoped by shopId), HMAC join tokens for Decision Circle deep links, Cloudinary API keys for catalog images, FCM tokens, voice notes in Firebase Storage, golden hour photos in Cloudinary, payment intent data (UPI reference only — no card data), kill-switch flags in Firestore, operator custom claims (shopId + role). Security controls: App Check on all callables, HMAC-SHA256 join tokens with 7-day TTL, multi-tenant isolation in firestore.rules by shopId field, RBI-guardrail forbidden vocabulary enforcement, Triple Zero rule predicate, weekly cross-tenant audit every Sunday. Can you validate my threat surface and flag anything I'm missing before I write the STRIDE matrix?"

Then create docs/threat-model.md with these sections:

# Yugma Dukaan — Threat Model
## 1. Asset Inventory
[Table: asset | custodian | classification | location]
Assets: Auth tokens, Firestore per-shop collections (projects/customers/udhaarLedger/operators/chatThreads/inventory/curatedShortlists/voiceNotes/golden_hour_photos), HMAC join token secret, Cloudinary credentials, FCM tokens, kill-switch flags, custom claims, payment UPI references

## 2. Trust Boundaries
[C4-style diagram referencing architecture-source-of-truth.md §3-4]
Boundaries: client (Flutter app) | Firebase Functions boundary | Firestore (multi-tenant rules layer) | Cloudinary | SMS gateway (phone OTP) | wa.me (whatsapp)

## 3. STRIDE Matrix
[Table: asset | S | T | R | I | D | E | current mitigation | residual risk]
Cover each asset from §1. For each STRIDE category: "current mitigation" (what's in place) + "residual risk" (what remains).
Reference specific controls: App Check, HMAC, firestore.rules, kill-switch, multi-tenant audit.

## 4. Top 5 Residual Risks
[Numbered list — highest-severity unmitigated risks]
Expected top risks based on architecture:
- Customer phone number in chat threads (operator-visible, immutable, no deletion path yet)
- No DPDP consent log cross-verification (consent_repo not yet wired — A5 fixes this, note as pending)
- Admin SDK bypass of firestore.rules in Cloud Functions (accepted: CF runs as service account with verified input validation)
- HMAC secret rotation procedure not automated (manual, risks split between environments)
- Single region (asia-south1) — outage = full outage (documented acceptance, RTO=4h)

## 5. Compensating Controls Summary
[Table: control | coverage | gaps]
Controls: App Check, HMAC join token, kill-switch, multi-tenant audit, Triple Zero rule predicate, TLS everywhere, per-shop Crashlytics tagging

## 6. Open Follow-ups
[List of items that will be patched in Phase B/C]
Include: iOS bundle ID verification, signupNewOperator claims scoping, PostHog data minimization, DPDP consent verification cross-check

Then update docs/architecture-source-of-truth.md §12.1: add a link to threat-model.md.

Commit A10: "docs(A10): STRIDE threat model — assets, trust boundaries, residual risks, compensating controls"

=== DONE CONDITION ===
- Branch feat/prod-readiness-A4-docs has 2 commits
- Privacy policy v0.1 has no blank [PLACEHOLDER] fields that are fillable by engineering
- Threat model covers all 11 assets with STRIDE analysis
- Codex consulted on threat surface before writing

DO NOT touch: any code files (*.dart, *.ts, *.astro), pubspec.yaml, workflows, firestore.rules
DO NOT commit actual reviewer credentials or keystore passwords to git
DO NOT merge or push. Leave for orchestrator.
