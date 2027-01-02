# Chakiri Sathi (exam-prep app; renamed from PrepOdisha on 2027-01-03, before that Pariksha Sathi) — start here

Owner prefers short answers and low token use. Don't retry the same thing many ways; give manual steps instead.
Owner does: sign-ins, OTPs/codes, payments, accepting terms, pasting secrets. Never type API keys into forms.

## Where things are
- Status: `docs/FEATURES.md` · decisions: `docs/DECISIONS.md` · history: `docs/CHANGELOG.md`
- App (Flutter 3.50.3, Android): `app/` · admin (Flutter Web): `admin/` · shared models: `packages/core/`
- Rules + tests: `firebase/firestore.rules`, `firebase/rules-test/` · content tools: `pipeline/`, `content/PROMPT.md`

## Accounts / infra (dev)
- GitHub: ranjanx0x-crypto/exam-app (PUBLIC since 2026-12-17 for free CI minutes; owner wants it private again before Play publish). CI builds release split APKs (artifact `ChakiriSathi-arm64-apk`).
- Collections: exams/subjects/topics/sets, `notes`, `users/{uid}` (goal/streak), `users/{uid}/topicProgress`.
- Launcher icon: `python app/tool/make_icon.py <res dir> <preview dir>` (no deps).
- Firebase: project `exam-app-dev-7c0de`, Firestore asia-south1, Google sign-in, admin site https://exam-app-dev-7c0de.web.app
- Owner uid 8hhYBO03u7ZJEGhzflkkK9ZoJDZ2 has admin claim. Plan: Spark (Blaze later).
- App ID is `in.chakirisathi.app` (owner decision 2027-01-03; permanent once on Play). The Kotlin namespace stays `com.examprep.exam_app`.

## Commands (PowerShell)
- Flutter: `$env:Path="C:\Users\Sasmi\dev\flutter\bin;C:\Program Files\Git\cmd;$env:Path"`; format with
  `C:\Users\Sasmi\dev\flutter\bin\cache\dart-sdk\bin\dart.exe format lib test`
- Tests: `app`/`admin`: `flutter analyze; flutter test` · core: `dart test` · pipeline: `npm test`
  · rules: `cd firebase/rules-test; npm run test:emu` (Java at C:\Program Files\Java\jdk-23\bin)
- Deploy rules: `firebase deploy --only firestore --project dev` · admin: build web then `--only hosting`
- Git: `C:\Program Files\Git\cmd\git.exe` (pushes work via stored login). End commits with
  `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Content (free, Claude Code + Pro): `cd pipeline; node src/local.js status` → write JSON to `content/inbox/`
  → `node src/local.js import`. Daily scheduled task `pariksha-sathi-daily-content` (11:00).

## Gotchas
- Flutter 3.47+: import `package:material_ui/material_ui.dart`, not `flutter/material.dart`.
- Built-in browser panel can't save downloads. APK: owner downloads from the CI run's Artifacts.
- Firebase CLI token: run `firebase projects:list` to refresh before REST calls.

## Owner rules (2026-12-27), these come first
- Only job exams: OSSC CGL, OSSSC CRE, Police SI, OCS, SSC CGL, SSC CHSL, RRB NTPC, IBPS PO. School, 12th and entrance are parked (hidden through `offeredCategories`); write nothing for them.
- App quality and full lessons come before more question sets. Lessons teach a beginner from zero, page by page (`content/PROMPT.md`; sample `content/lessons/percentage.*.md`). Never publish summary-only lessons again.
- Home stays one simple screen: pick exam, six buttons, one next step.
- Papers and notices open inside the app. Only "Apply" or "official site" may leave it.
- Import with paths from `pipeline/`: `../content/inbox/<file>`. Link form for boards without PDF addresses: `page#pdf=<notice text>`.
- Full lessons are written by `node src/lessons.js write --publish --wait` (from `pipeline/`) with the owner's free Gemini key, saved by the owner as the Windows user variable `GEMINI_API_KEY`. Never read, print or type the key. With `--wait` it retries every hour when the free limit is empty; run it in a Terminal tab. The first two lessons were read and approved on 27 Dec 2026; spot-check history, polity and Odisha lessons next. Held-back lessons: `content/lessons/auto/*.review.txt`.
- Gemini free plan: 20 requests per day per model (about 60 in all), so the queue is: `papers.js <examId> --wait` (2 requests a paper), then `lessons.js` (3 or more a lesson). Next improvement: put several lessons in one request. Do not use extra Google projects or keys to get around the limit.
- Owner (2026-12-27): topics must read like a book: the entire syllabus in the exam pattern, everything in detail; key ideas are a separate short part. One lesson (about 4,500 words) is enough for a narrow topic (Coding-Decoding) but NOT for a broad one (Ancient India, Constitution, General Science, Odia Grammar): split those into several chapter lessons. Built: `lessons.js` plans chapters (`outlines.json`) and writes exam by exam in EXAM_ORDER; the app shows chapters from 0.2.2. Check with `node src/lessons.js write --limit 0`.
- Scheduled tasks `prepodisha-auto-continue` and `pariksha-sathi-daily-content` are paused; ask the owner before resuming.

## Next (2026-12-16): all 15 milestones built; owner steps in `docs/OWNER_STEPS.md`, release in `docs/RELEASE.md`.
- AdMob done (IDs in release workflow, privacy msgs, PG). Waiting on owner: 2-step verification → Play sign-up + USD 25, AdMob payment profile, app ID choice.
- 2026-12-16: calendars/PYQ filled from official sites (OSSC/OSSSC/OPSC postback rule in PROMPT.md); new `topics` import (book chapters, BSE +31); content task now 11:00+19:00, 10 sets/8 notes per run. Police SI site was down.
- Daily run (content/PROMPT.md) now also: doubts, exam calendar + FCM push, `deletions`, `remind`, weekly PYQ links.
- No Android SDK on this PC: APKs/AABs build only in CI. `gh` not installed.
- Blaze-only gaps: server purchase check, parent email verification, phone OTP, server-graded mocks.
