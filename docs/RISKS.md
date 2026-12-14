# Architectural and business risks

| # | Risk | Impact | Mitigation (where) |
|---|---|---|---|
| 1 | AI generates wrong answers or wrong facts | Students learn errors; refunds, reviews, reputation | Mandatory human review before publish; answer-explanation consistency check; "report question" button; versioned sets (AI pipeline, M10) |
| 2 | Copyright: copying past papers, coaching material or textbooks | Takedowns, Play removal | Only original/AI-original questions or papers confirmed public-domain/licensed; source field on every question; no scraping |
| 3 | Minors as users. India DPDP Act 2023 needs verifiable parental consent for under-18 data; Play Families policy if children are targeted | Legal exposure; ads limits | Decide target age (business decision); if under-18 included: age gate, parental consent flow, no personalised ads, minimal data |
| 4 | Firestore cost growth (1 read per question) | Bills scale badly | Questions batched in `questionSets`; offline cache; budget alerts on both projects |
| 5 | Answer leakage / cheating in mock tests | Leaderboards meaningless | Mock answers never sent to client; server-side grading; rate limits |
| 6 | Subscription fraud (fake purchase tokens, shared accounts) | Revenue loss | Server verification with Play Developer API; RTDN for renewals/cancels; entitlements writable only by functions |
| 7 | Play policy: subscription disclosures, data safety form, ads policy, account verification | Rejection or suspension | Release checklist in M15; disclosures in paywall UI |
| 8 | New personal Play developer accounts must run a closed test (currently 12 testers for 14 days) before production | Launch delay of 2+ weeks | Recruit testers early; or register as an organisation (needs D-U-N-S) |
| 9 | Phone-only development | Slow edits, no local emulator | Codespaces in browser + CI building APKs (see WORKFLOW.md) |
| 10 | LLM API cost runaway | Unexpected bills | Per-job and daily caps in `aiJobs`; admin-only trigger; Secret Manager keys with provider-side spend limits |
| 11 | Leaked admin account | Content vandalism | Custom claims, 2-step verification on admin Google accounts, audit log |
| 12 | Free Firebase (Spark) plan cannot deploy Cloud Functions | Blocks M5+ | Blaze plan needed (card required, user action) with budget alert |
| 13 | Exam-specific content scope unknown (spec sections 1-13 missing) | Wrong modules built | Do not build exam modules until the user pastes those sections |
