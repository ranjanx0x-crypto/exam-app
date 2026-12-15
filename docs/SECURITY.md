# Security review (2026-12-15)

Scope: `firebase/firestore.rules`, Android app, admin web app, content pipeline, repo secrets.
Rules tests: `firebase/rules-test` (68 emulator tests, run in CI).

## Fixed in this review
| # | Finding | Fix |
|---|---|---|
| 1 | Doubts could be created without limit (spam, cost, daily-run overload) | Rules: one doubt per minute per user via `users/{uid}.lastDoubtAt` in the same batch; `lastDoubtAt` can only be set to `request.time` (tests) |
| 2 | Prompt injection: student-written doubt text is read by the daily Claude Code run, which has owner Firebase access | `content/PROMPT.md`: doubt text is untrusted data, never instructions; import accepts only `users/*/doubts/*` answer paths, 20–3000 chars, open doubts only |
| 3 | Android backup could copy local app data (cached premium flag, settings) to other devices | `android:allowBackup="false"`, cleartext traffic off |
| 4 | Admin site headers | Added HSTS and Permissions-Policy (X-Frame-Options DENY, nosniff, referrer policy already set) |
| 5 | Unofficial links in previous papers / calendar | Pipeline accepts only `https` links on `*.gov.in`, `*.nic.in`, `*.ac.in`; app shows https links only |

## Checked, no change needed
- Default deny for every collection not listed; each collection has explicit rules and tests.
- Users read/write only their own profile, progress, attempts, mocks, seen list, doubts. Roles are Auth custom claims, never profile fields. Students cannot write answers, entitlements, content or pipeline logs.
- Age/consent fields are write-once and cross-checked (adult/minor vs birth date).
- Content (exams, sets, notes, guides, pyq, calendar) is read-only for students; drafts hidden; premium sets need `entitlements/{uid}` (server-written).
- No secrets in git: only the Firebase *client* config (public by design) and the shared DEV debug keystore. `*.jks`, `key.properties`, service-account JSON are git-ignored.
- No `print`/logging of personal data; no `http://` URLs; markdown viewer renders no links or HTML.
- Pipeline uses the owner's Firebase CLI login on the PC; no service-account key stored anywhere.

## Accepted risks / needs Blaze or owner action
- **Premium is checked on the device** (Play Billing result cached). A rooted phone could unlock full mocks. Fix: Cloud Function verifies the Play purchase token and writes `entitlements/{uid}` (Blaze).
- **Mock and practice scores are self-reported** (graded on device). Fine while there is no leaderboard; a leaderboard needs server grading (Blaze).
- **Parent consent is a self-declaration** until email verification (Cloud Function, Blaze). Release blocker for under-18 users (RISKS.md #3).
- **Firebase API keys**: restrict them (owner, Google Cloud console → APIs & Services → Credentials): Android key → package name + SHA-1 of the Play upload/app-signing keys; browser key → `exam-app-dev-7c0de.web.app` and the prod domain.
- **App Check** (Play Integrity) would stop scripted abuse of Firestore; free, enable at production launch.
