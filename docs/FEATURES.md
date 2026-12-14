# Features: completed and pending

Legend: ✅ done and tested · 🟡 partial · ⏳ pending · ⛔ blocked on user

## Milestones (spec section 16 order)

| # | Milestone | Status |
|---|---|---|
| 1 | Architecture | ✅ `docs/ARCHITECTURE.md`, `docs/RISKS.md` |
| 2 | Project structure | ✅ |
| 3 | Flutter foundation | ✅ see below |
| 4 | Authentication | ✅ Google sign-in, sign-out, auth guard, profile doc (verified on a real phone 2026-12-14). Phone OTP ⏳ (likely needs Blaze). Account deletion ⏳ (Play requirement; via Cloud Function, M13) |
| 5 | Firebase config, real security rules, rule tests | 🟡 dev project, Firestore (Mumbai), `users` rules + 15 emulator tests done. Cloud Functions ⛔ Blaze plan. Prod project ⏳ |
| 6 | Student dashboard | ⏳ |
| 7 | Examination modules | ⛔ spec sections 1-13 not provided |
| 8 | Question banks | ⛔ same |
| 9 | Quizzes and mock tests | ⏳ |
| 10 | AI content engine | ⏳ needs LLM API key in Secret Manager (user) |
| 11 | Admin dashboard (Flutter Web) | ⏳ |
| 12 | Subscriptions and ads | ⏳ ⛔ Play Console + AdMob accounts (user) |
| 13 | Security testing | ⏳ |
| 14 | Integration testing | ⏳ |
| 15 | Production deployment / Play release package | ⏳ |

## Milestone 3 detail

✅ Flutter app scaffold (Android), package `exam_app`
✅ Material 3 light/dark theme, theme choice persisted
✅ go_router navigation (home, settings, server connection)
✅ Localisation via gen-l10n (English); language picker appears automatically once a 2nd language exists
✅ Firebase config from build defines, no hard-coded or fake keys; honest "not configured" / "failed" states
✅ Central error reporter (Crashlytics hook point)
✅ Unit + widget tests, `flutter analyze` clean
✅ CI: format, analyze, test, debug APK artifact
✅ Codespaces dev container
✅ Firestore rules locked (deny-all) until milestone 5

## Decisions needed from the user

1. App name and brand (current "Exam Prep" is provisional).
2. Android application ID (provisional `com.examprep.exam_app`). **Cannot change after first Play upload.**
3. Target languages (spec sections 1-13).
4. Target age group: under-18 users trigger parental-consent and ads restrictions (RISKS.md #3).
5. Play developer account type: personal (closed-test rule) or organisation (D-U-N-S).
