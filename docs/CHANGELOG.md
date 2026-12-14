# Changelog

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
