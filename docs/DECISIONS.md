# Owner decisions

| Date | Decision | Consequence for the build |
|---|---|---|
| 2026-12-14 | Exams at launch: Odisha state jobs (OSSC, OSSSC, OPSC, Odisha Police…), central govt jobs (SSC, RRB, IBPS/SBI), entrance exams (JEE, NEET, CUET…), school boards (Class 10/12) | Exams are data (`docs/CONTENT_SCHEMA.md`); add an exam **category** field so the dashboard groups them. Exact exam list, syllabus and paper patterns still to be supplied or researched per exam. |
| 2026-12-14 | Languages: **English + Odia** (app UI and questions) | Add `app_or.arb`; Odia UI strings need native-speaker review before release. Question sets carry `language`; the same set may exist in both languages. |
| 2026-12-14 | Users **include under-18** | India DPDP Act 2023: verifiable parental consent before processing a child's data; no behavioural tracking or targeted ads for under-18. Needs: age/date-of-birth step after sign-in, parent consent flow, ads non-personalised (and child-directed tagging) for minors, Play "target audience" 13+ declaration. See RISKS.md #3. |
| 2026-12-14 | Firebase Blaze plan: **later** | Keep building Spark-compatible parts (admin dashboard, Odia UI, age gate). Blocked until Blaze: mock-test server grading, AI pipeline, subscriptions verification, account deletion, phone OTP. |
| 2026-12-14 | Dev Firebase client config committed (`app/env/firebase.dev.json`) | Prod config stays out of git. |

| 2026-12-14 | App name: **Pariksha Sathi** | App title and Android label updated. Check Play Store / trademark for conflicts before release. |
| 2026-12-14 | Premium: **Rs 49/month, Rs 399/year** (Play subscriptions) | Configure base plans in Play Console (M12). |
| 2026-12-14 | Application ID: decide later | Placeholder `com.examprep.exam_app` until M15; changing it then means a new Firebase Android app + SHA registration. |
| 2026-12-26 | Application ID: **`in.prepodisha.app`** (permanent) | Set in the app and registered in dev Firebase. Older test APKs (`com.examprep.exam_app`) are a separate app: uninstall them. |

| 2026-12-14 | Content must be generated **automatically**: exams, syllabi and questions by AI | Pipeline `pipeline/` (M10). |
| 2026-12-14 | AI provider: **Claude API** (`claude-opus-5-5`), owner's own API key | Key stored only as GitHub secret `ANTHROPIC_API_KEY`, entered by the owner. Server-side refusal fallback enabled. |
| 2026-12-14 | Runs on **GitHub Actions** (free), daily schedule + manual trigger | Owner adds Firebase service-account JSON as secret `FIREBASE_SERVICE_ACCOUNT`. |
| 2026-12-14 | Publishing: **fully automatic** (no human or second-AI review) | Accepted risk (RISKS.md #1): wrong answers can reach students. Mitigations kept: strict format validation, duplicate check, model told to drop uncertain questions, every item tagged `aiGenerated` with model + run id so bad batches can be unpublished. |

| 2026-12-14 | **Free only**: generate content with Claude Code on the owner's PC (Claude Pro plan), not the paid API | `content/PROMPT.md` + `pipeline/src/local.js` (Firebase CLI login, no keys). Daily scheduled task on the PC; PC must be on; uses Pro usage limits. The paid API workflow stays available but manual-only (no schedule). Supersedes the two "Claude API" / "GitHub Actions" rows above for daily use. |
| 2027-01-03 | First Play release is **18+ only** (replaces under-18 use of 2026-12-14 for now) | Parent consent cannot be verified without Cloud Functions (Blaze). Every exam in the app is a job exam. |
| 2027-01-03 | Free: all lessons, first test per topic, pattern test 1, previous papers with tests, GK, dates, doubts. Premium: unlimited mocks, pattern tests 2–5, extra topic tests, no ads | Board papers are never sold. Locks start only once `prepodisha_premium` is on sale in Play. |
| 2027-01-03 | Name **Chakiri Sathi** (ଚାକିରି ସାଥୀ), app ID `in.chakirisathi.app`, subscription `chakiri_sathi_premium`, new icon | Another app called "Prep Odisha" is on Play. No app with the new name was found on Play. |

## Still open
- Play Console account type (personal vs organisation).
