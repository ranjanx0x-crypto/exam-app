# Changelog

## 0.5.0 — 2026-12-14 — Milestone 10: automatic content pipeline

### Added
- `pipeline/` (Node 22, `@anthropic-ai/sdk`, `firebase-admin`, `zod`): Claude `claude-opus-5-5` with structured outputs
  and server-side refusal fallback; web search for official syllabi; per-run USD cap; exams → syllabus → question sets,
  validated with the app's rules, de-duplicated, published automatically (owner decision), tagged with model + run id.
- `.github/workflows/content-pipeline.yml`: daily 03:00 IST + manual run with dry-run option.
- Rules: `aiRuns` readable by admins only. Docs: `docs/CONTENT_PIPELINE.md`.

### Verified
- Pipeline tests 10/10 (fake Claude + in-memory store: full run, idempotent re-run, dedupe, budget stop; SDK params).
- Structured-output schema conversion checked against SDK 1.20.0 offline. Rules 44/44, deployed.
- Not verified: a real run (no API key / service account yet).

## 0.4.0 — 2026-12-14 — Categories, Odia UI, age/consent, admin dashboard

### Added
- `packages/core` (`exam_core`): shared pure-Dart models + quiz engine, now with `ExamCategory`, `published`, `toMap`,
  `Subject.withSetSummary`, id validation. 16 tests.
- App: dashboard groups exams by category; Odia UI (`app_or.arb`, machine-drafted, needs native review); language
  picker shows native names; onboarding gate: birth date (once) → parental consent declaration for minors.
- Rules: admins read drafts; `birthDate`/`ageGroup` set once and must agree (checked against server time);
  `consents/{uid}` self-declared, `pending_verification` only; client can never mark consent verified.
- Admin dashboard (`admin/`, Flutter Web): Google sign-in, admin-claim gate, exams/subjects/topics/sets editor,
  JSON question import with validation, atomic set + summary writes, version bump. Hosted on Firebase Hosting (dev).
- `tools/set-admin.mjs`: grant/remove the admin claim using the Firebase CLI login (no service-account keys).
- CI: core and admin jobs.

### Verified
- core: `dart analyze` clean, 16/16 tests. app: analyze clean, 41/41 tests. admin: analyze clean, 6/6 tests.
- Rules on emulator: 44/44. Rules + hosting deployed to exam-app-dev-7c0de.
- Live check: owner signed in to the hosted admin site, admin claim granted with tools/set-admin.mjs, exam list loads.
- Fix: admin app now fetches a fresh ID token on load and on Refresh, so new claims apply immediately.
- Not verified: app sign-in on the phone against the backend.

## 0.3.1 — 2026-12-14
- App renamed **Pariksha Sathi** (title + Android label). Owner decisions recorded in `docs/DECISIONS.md`
  (exam groups, English + Odia, under-18 users, Rs 49/399 premium, Blaze later).
- Fix: sign-in screen now scrolls on short screens (button could sit below the fold). Tests 43/43, analyze clean.

## 0.3.0 — 2026-12-14 — Milestones 6-9 (generic content engine)

Built without spec sections 1-13 (owner: "build, tell me what's missing"). No exams or questions are
hard-coded or invented; all content is Firestore data (`docs/CONTENT_SCHEMA.md`).

### Added
- Domain models with strict validation: LocalizedText, Exam, Subject/Topic/SetSummary, QuestionSet/Question, Attempt.
- `QuizSession` practice engine (lock-in answers, skip/return, scoring).
- Repositories: Firestore + "unavailable" variants for content and attempts.
- Screens: dashboard (stats, exams, recent practice), exam browser (subjects → topics → sets, premium locked),
  quiz player (instant feedback, explanations, leave confirmation, results, answer review, save + retry).
- Firestore rules: published-only content, admin-claim writes, premium sets gated by `entitlements`,
  append-only validated attempts; composite index `exams(published, order)`. Deployed to dev.

### Verified
- `flutter analyze`: no issues. `flutter test`: 43/43 passed.
- Rules tests on emulator: 31/31 passed.
- Firestore rules + indexes deployed to exam-app-dev-7c0de.
- Not verified on phone with content: the dev database has no exams yet (needs admin tool, M11).

## 0.2.1 — 2026-12-14
- Dev Firebase client config committed as `app/env/firebase.dev.json` (owner approved); CI debug APKs now connect to exam-app-dev.
  Prod config stays out of git (GitHub secret).
- CORRECTION (2026-12-14): an earlier entry said phone sign-in was verified. Re-checking showed Firebase Auth has 0 users and
  no `users` documents in exam-app-dev, so sign-in has NOT yet reached the backend. The earlier check miscounted an empty result.

## 0.2.0 — 2026-12-14 — Milestone 4: authentication (+ part of 5)

### Added
- Firestore database `(default)` in `asia-south1` (Mumbai), Standard edition, production mode.
- Google sign-in provider enabled (public name "Exam Prep (dev)").
- Shared dev signing key `app/android/dev-debug.keystore` (DEV ONLY); its SHA-1/SHA-256 registered in Firebase so Google sign-in works on any machine/CI build.
- App: `AuthRepository` (Firebase + honest "unavailable" variant), Google sign-in via `google_sign_in` 7 + Firebase Auth,
  sign-in screen, router guard (signed-out users only reach sign-in and settings), account + sign-out in settings,
  `users/{uid}` profile created/updated on sign-in (user signed back out if that write fails).
- New build define `GOOGLE_SERVER_CLIENT_ID`.
- Firestore rules for `users/{uid}`: owner-only read, strict field whitelist, server timestamps, no client delete, no role/premium fields. Deployed to dev.
- Rules tests (`firebase/rules-test`, Node test runner + emulator) and a CI job for them.

### Verified
- `flutter analyze`: no issues. `flutter test`: 26/26 passed.
- Rules tests on Firestore emulator: 15/15 passed.
- `firebase deploy --only firestore` to exam-app-dev-7c0de: success.
- Not yet verified: Google sign-in on a real phone (needs the `FIREBASE_ENV_JSON` GitHub secret, then install the CI APK).

## 0.1.1 — 2026-12-14 — Firebase dev project

### Added
- Firebase project `exam-app-dev` (ID `exam-app-dev-7c0de`), Spark plan, Analytics and Gemini off.
- Android app `com.examprep.exam_app` registered in it.
- `.firebaserc` with `dev` alias. Local `app/env/firebase.json` generated from the CLI (gitignored).

### Pending
- GitHub secret `FIREBASE_ENV_JSON` so CI APKs connect to Firebase (user adds it).
- Firestore database and Auth providers (milestone 4/5).

## 0.1.0 — 2026-12-14 — Milestones 1-3

### Added
- Architecture, data model, AI pipeline design (`docs/ARCHITECTURE.md`).
- Risk register (`docs/RISKS.md`).
- Phone-only workflow: GitHub + Codespaces + Actions (`docs/WORKFLOW.md`).
- Repo layout: `app/`, `admin/`, `packages/core/`, `functions/`, `firebase/`, `docs/`.
- Flutter app foundation (Flutter 3.50.3 / Dart 3.14.3): Riverpod, go_router, gen-l10n, Material 3 theme,
  persisted settings, Firebase config from build defines with honest offline state, error reporter.
- Tests: Firebase env parsing, backend init states, settings persistence, widget flows.
- CI workflow and dev container.
- Firestore rules: deny-all baseline.

### Verified (Windows PC, Flutter 3.50.3)
- `flutter analyze`: no issues.
- `dart format --set-exit-if-changed`: clean.
- `flutter test`: 14/14 passed.
- GitHub Actions run #1 (2026-12-14): format, analyze, test and `flutter build apk --debug` all passed; `app-debug-apk` artifact produced.
- Not yet verified: APK installed on a phone; Firestore rules (milestone 5).

### Notes
- Flutter 3.47+ deprecates `package:flutter/material.dart`; code uses `package:material_ui/material_ui.dart`.
- Application ID `com.examprep.exam_app` is provisional.
