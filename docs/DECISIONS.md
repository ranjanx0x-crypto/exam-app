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

## Still open
- Android application ID (permanent after first Play upload).
- Play Console account type (personal vs organisation).
