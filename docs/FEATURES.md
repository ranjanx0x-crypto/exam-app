# Features: completed and pending

Legend: ✅ done and tested · 🟡 partial · ⏳ pending · ⛔ blocked on user

## Milestones (spec section 16 order)

| # | Milestone | Status |
|---|---|---|
| 1 | Architecture | ✅ `docs/ARCHITECTURE.md`, `docs/RISKS.md` |
| 2 | Project structure | ✅ |
| 3 | Flutter foundation | ✅ see below |
| 4 | Authentication | ✅ Google sign-in, sign-out, auth guard, profile doc. 🟡 NOT yet verified against the backend (0 Auth users as of 2026-12-14). Phone OTP ⏳ (likely needs Blaze). Account deletion ✅ (in-app request, processed by the daily run) |
| 5 | Firebase config, real security rules, rule tests | 🟡 dev project, Firestore (Mumbai), rules for users/content/attempts/entitlements + 31 emulator tests. Cloud Functions ⛔ Blaze plan. Prod project ⏳ |
| 6 | Student dashboard | ✅ greeting, stats (quizzes, questions, accuracy), published exams, recent practice |
| 7 | Examination modules | ✅ generic, data-driven: exam → subjects → topics → sets (`docs/CONTENT_SCHEMA.md`). ⛔ actual exam list/content: spec sections 1-13 |
| 8 | Question banks | 🟡 schema + validation + premium gating done. No content yet: needs admin dashboard (M11) or AI pipeline (M10) |
| 9 | Quizzes and mock tests | 🟡 practice quiz done (instant feedback, explanations, skip, review, saved history). Timed mock tests with server grading ⛔ Blaze (Cloud Functions) |
| 10 | AI content engine | ✅ free path live: Claude Code (Pro) + `pipeline/src/local.js` import via Firebase CLI login; daily scheduled task on owner's PC (11:00). First batch published 2026-12-14: 16 exams, 2 syllabi, 2 sets. 🟡 paid API workflow built, manual-only, unused |
| 11 | Admin dashboard (Flutter Web) | 🟡 built + deployed to https://exam-app-dev-7c0de.web.app: admin-claim gate, exams (categories, EN/OR names, publish), subjects, topics, question-set editor with validation, JSON import. Owner account is admin (dev); sign-in + gate verified live. Audit log ⏳ |
| 12 | Subscriptions and ads | ✅ code + tests in test mode (Play Billing Rs 49/399, AdMob test ids, UMP, minors non-personalised). ⛔ activation: owner's Play Console + AdMob (`docs/OWNER_STEPS.md`); server purchase check needs Blaze |
| 13 | Security testing | ✅ `docs/SECURITY.md`: review + fixes, 68 rules tests. ⛔ server-side premium/consent checks need Blaze; owner: restrict API keys |
| 14 | Integration testing | ✅ end-to-end student journey test (CI) + unit/widget/rules/pipeline suites. Manual phone checks: `docs/RELEASE.md` |
| 15 | Production deployment / Play release package | ✅ package ready (`docs/RELEASE.md`, `docs/store/`): signing, policy/terms hosted, account deletion, listing EN/OR, data safety, screenshots, icon. ⛔ owner: Play Console, upload key, prod Firebase/Blaze, feature graphic |

## Milestone 3 detail

✅ Flutter app scaffold (Android), package `exam_app`
✅ Material 3 light/dark theme, theme choice persisted
✅ go_router navigation (home, settings, server connection)
✅ Localisation via gen-l10n (English); language picker appears automatically once a 2nd language exists
✅ Firebase config from build defines, no hard-coded or fake keys; honest "not configured" / "failed" states
✅ Central error reporter (Crashlytics hook point)
✅ Unit + widget tests, `flutter analyze` clean
✅ CI: format, analyze, test, release split APK (artifact `ChakiriSathi-arm64-apk`, 10.5 MB zipped)
✅ Codespaces dev container
✅ Firestore rules locked (deny-all) until milestone 5

## New work from owner decisions (docs/DECISIONS.md)

✅ Exam categories on dashboard (Odisha state jobs, central govt jobs, entrance, school boards)
🟡 Odia UI translation (`app_or.arb`) done; ⛔ native-speaker review before release
🟡 Age step (set once, server-checked) + parent/guardian declaration for under-18. ⛔ RELEASE BLOCKER: parent email verification (Cloud Function, Blaze)
✅ Ads: non-personalised for minors (M12)

## Chakiri Sathi v2 (docs/PRODUCT_SPEC.md)

✅ Brand Chakiri Sathi (blue #0B3A8C + gold #F6B91A), launcher icon (`app/tool/make_icon.py`)
✅ First launch: language (Odia first) → sign-in → age/consent → goals (goalExams, dailyMinutes)
✅ 5 tabs: Home (goal, today's plan, stats, weak topics) · Learn (subjects → topic notes + mark read + topic test) · Practice (topic-wise; others coming soon) · Updates (coming soon) · Profile
✅ Collections: `notes`, `users/{uid}/topicProgress`; users goal/streak fields. Rules deployed to dev
✅ Content (dev): notes (EN+OR) for every syllabus topic and 231 practice sets (3,464 questions; every topic × language has at least one set) for OSSC CGL, OSSSC CRE, Police SI, BSE 10, OCS; pipeline kind `notes`. SSC CGL (2026-12-18): notes for every topic except current events, EN+OR sets for all Paper I topics, EN sets for Statistics Paper II
✅ Exam guide screen (`examGuides/{examId}`: eligibility, stages, paper pattern, syllabus + focus, Start preparation) and guided path (series → topics: notes then practice, progress). Live for OSSC CGL, OSSSC CRE, Police SI, BSE 10, OCS (verify patterns against official notices)
✅ Difficulty easy/medium/hard on questions (`difficulty`) and sets (`level`); untagged = medium
✅ Mock tests from the guide's blueprint: sections, count, duration, countdown + auto-submit, palette, mark-for-review, negative marking, section analysis; bank-assembled with seen ids per user (`users/{uid}/seenQuestions`, `mockAttempts`), rules + tests
✅ Optional exam-pace timer on practice sets
✅ Notes (EN+OR) for every syllabus topic of the 5 target exams (criminal law, human rights, Odia grammar/literature, writing skills added 2026-12-15)
🟡 Bank: every chapter of the 5 target exams has at least one EN and one OR set (198 sets / ~2,970 Q added 2026-12-17 for book chapters). Easy and hard sets now exist in both EN and OR (2026-12-17). Older ~2,600 questions untagged (count as medium). Keep growing easy + hard per exam toward 25/45/30 (ongoing via daily content task) SSC CGL: every topic except current events has EN+OR sets; SSC CHSL: notes for all topics, 19 sets so far (2026-12-19). OCS: hard set in both languages for every topic (2026-12-22). Police SI: hard sets in both languages for all maths topics.
✅ Previous papers (2026-12-30): real papers for 7 of 8 exams, opened in the app; most are copies from free paper sites and labelled so. Tests from them for OSSC CGL, Police SI, OCS, SSC CHSL and RRB NTPC; the rest are waiting for the free Gemini queue. IBPS PO: none exist. + 5 fixed pattern tests per exam, labelled not real papers. 🟡 owner: the right to use copies in a paid app is not confirmed
✅ Exam calendar (Updates tab) + FCM push for goal exams, sent from the local daily run (free). 🟡 no confirmed dates yet; daily run fills from official sites
✅ Weak areas (marked + auto from scores) and Ask a doubt (AI answer from the daily run, within ~24 h). ⛔ human experts: owner decision (spec open question 1)
⏳ Daily test · ⛔ Hindi (owner decision)

## Decisions needed from the user

See "Still open" in `docs/DECISIONS.md` (app name, application ID, price, Play account type).
