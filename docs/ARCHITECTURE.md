# Architecture

Status: decided at milestone 1. Changes need a note in `CHANGELOG.md`.

## 1. Components

| Component | Tech | Folder | Hosting |
|---|---|---|---|
| Student app | Flutter (Android first), Riverpod, go_router, gen-l10n | `app/` | Google Play |
| Admin dashboard | Flutter Web (same language and shared models as the app) | `admin/` | Firebase Hosting |
| Shared models | Dart package (question, exam, attempt models + validation) | `packages/core/` | used by `app/` and `admin/` |
| Backend logic | Cloud Functions for Firebase, 2nd gen, TypeScript, Node 22 | `functions/` | Firebase |
| Database | Cloud Firestore | `firebase/firestore.rules`, `firestore.indexes.json` | Firebase |
| Auth | Firebase Authentication (Google sign-in + phone OTP; email optional) | — | Firebase |
| AI question pipeline | Cloud Functions + Cloud Tasks queue + LLM API (provider pluggable; default Anthropic Claude) | `functions/src/ai/` | Firebase |
| Subscriptions | Google Play Billing (`in_app_purchase`) + server verification (Play Developer API) + Real-time Developer Notifications via Pub/Sub | `app/`, `functions/src/billing/` | Play + Firebase |
| Ads | Google AdMob (`google_mobile_ads`) + UMP consent SDK; disabled for premium users | `app/` | AdMob |
| Crash/analytics | Firebase Crashlytics + Google Analytics for Firebase | `app/` | Firebase |
| Remote config | Firestore `config/app` doc (min version, feature flags) | — | Firebase |

Why Flutter Web for admin: one language (Dart), shared validated models, no second toolchain on a phone-only workflow.

## 2. Data model (Firestore)

```
users/{uid}                     profile, language, examTargets      (owner read/write, limited fields)
users/{uid}/attempts/{attemptId} quiz/mock results                   (owner read; written by function for mocks)
entitlements/{uid}              plan, expiry, purchaseToken hash    (owner read; FUNCTIONS ONLY write)
exams/{examId}                  exam metadata                       (public read when published)
exams/{examId}/syllabus/{nodeId} subject/topic tree                 (public read)
questionSets/{setId}            ~25-50 published questions per doc  (signed-in read; premium sets gated by rule)
mockTests/{mockId}              paper layout, timing, question refs (signed-in read)
mockKeys/{mockId}               correct answers                     (NO client read; graded by function)
questionDrafts/{draftId}        AI output awaiting human review     (admin only)
aiJobs/{jobId}                  generation job state, cost          (admin only)
config/app                      minVersion, flags                   (public read)
auditLog/{id}                   admin actions                       (admin read, functions write)
```

Design rules:
- Questions are batched into `questionSets` so one quiz costs 1-2 reads, not 1 per question.
- Practice quizzes may check answers on the device (answers ship inside the set). Mock tests never ship answers to the device: submission goes to a callable function that grades against `mockKeys`.
- Anything that grants money-related rights (`entitlements`) is written only by Cloud Functions after verifying with Google Play.
- Admin rights are Firebase Auth custom claims (`admin: true`, `editor: true`), set by a function, checked in rules.

## 3. AI question-generation pipeline

```
Admin picks exam/topic/count  ->  aiJobs doc  ->  Cloud Task per batch
  -> LLM call (structured JSON output, schema-validated)
  -> automatic checks: schema, 4 options, 1 correct, no duplicates (normalised text hash + embedding similarity),
     language check, banned-content check, cost cap per job/day
  -> questionDrafts (status: pending_review)
  -> human editor approves / edits / rejects in admin dashboard
  -> publish function packs approved questions into questionSets (versioned)
```

- API keys live in Google Secret Manager (`defineSecret`), never in the app or repo.
- Every generated question stores provider, model, prompt version, and reviewer uid.
- Nothing AI-generated reaches students without human approval (accuracy risk, see RISKS.md).

## 4. App structure (`app/lib/src/`)

```
bootstrap/   Firebase config from --dart-define, startup, backend status
core/        theme, router, settings, error reporting
features/    one folder per feature: home, settings, system, auth (M4), exams (M7), quiz (M9) ...
l10n/        ARB files; English now, further languages once the spec lists them
```

State: Riverpod. Navigation: go_router. Settings: shared_preferences.

Firebase config is passed at build time with `--dart-define-from-file=env/firebase.json`
(file is gitignored). With no config the app runs and says plainly that the backend is not configured.
No fake keys anywhere.

## 5. Environments

| Env | Firebase project | Use |
|---|---|---|
| dev | `<name>-dev` | development, emulators, test data |
| prod | `<name>-prod` | Play Store builds only |

Two projects keep test data and AI experiments away from real users and billing.

## 6. Release pipeline

GitHub Actions: analyze + test on every push; debug APK artifact; on tag `v*` build signed AAB
(upload key from GitHub encrypted secrets) for Play Console internal testing. Play App Signing holds the app signing key.
