# Changelog

## App 0.3.1 — 2027-01-03 — Easier to read

- Space between answer boxes, paper cards and PDF buttons.
- Dark mode: dark blue icons, lesson headings, the exam timer, dates on Updates and the chosen answer of a full test are readable.

## App 0.3.0 — 2027-01-03 — New name: Chakiri Sathi

- New name, icon, banner and app ID (docs/DECISIONS.md). The new ID installs next to the old app; progress is kept in the Google account.
- Name changed in 42 live documents and the 21 retyped PDFs.
- Includes everything of 0.2.9, which was not released.

## App 0.2.9 — 2027-01-03 — Ready for Play

- Free and Premium split (docs/DECISIONS.md). Banners at the end of Practice, Updates, the exam's topic list and Previous papers; none in lessons or tests.
- Billing: Premium ends when Play no longer reports the subscription; a pending payment does not unlock; plan buttons say month or year.
- Under 18 is stopped after the birth-date step; the parent form is removed.
- Release bundle works without `FIREBASE_ENV_JSON`. Store text, banner, terms and privacy updated.
- Not checked: real purchases and real ads on a phone.

## 0.2.8 (2027-01-02)

- Two new exams: SBI PO (59 topics) and SBI Clerk / Junior Associate (60 topics), in the Bank group, with lessons, tests, guide, full test and one practice paper each. Patterns are from SBI's own 2026-27 notices.
- New lessons: email, situation analysis, report and précis writing, and the history and role of SBI.
- Four more Bank exams on the server: IBPS Clerk (60 topics), IBPS RRB Officer Scale I (61), IBPS RRB Office Assistant (61) and RBI Assistant (60), each with guide, full test and one practice paper. Patterns are from the 2026 IBPS and RBI notices. New lesson: Regional Rural Banks and NABARD.

## 0.2.6 (2027-01-02)

- Previous papers page: a new part, "Practice papers by PrepOdisha", with full-length papers in the exam's pattern, in English and Odia. They are written by PrepOdisha and marked as not real previous papers.
- They are stored in `practice` of `pyq/{examId}`, apart from `papers`, so app 0.2.5 and older do not show them (they would have called them real). Publisher: `node src/practice.js ../content/practice/<file>.json`, from `pipeline/`.

## 0.2.5 (2027-01-02)

- Two new exams: OPSC ASO (Assistant Section Officer) and OSSSC RI (Revenue Inspector, with ARI, Amin, Statistical Field Surveyor and ICDS Supervisor), with topics, lessons, practice sets, full test, previous papers and, for ASO, the 17 January 2027 exam date.
- Home page: exams are grouped by board (OPSC, OSSC, OSSSC, Odisha Police, SSC, Railway, Bank).
- ASO syllabus and papers are from opsc.gov.in. The RI pattern comes from exam-guide websites and says so in the app.

## Unreleased (2026-12-30)

- Real previous papers for 7 of the 8 exams (none for IBPS PO: IBPS does not give out its papers). Papers that are not on the board's own site have status `copy`, open from a public Drive file and say so in the app.
- 26 papers whose correct answers are marked in the paper are tests with those answers (`papers.js publish`, `answers: "board"`): OSSC CGL 6, Police SI 5, SSC CHSL 6, RRB NTPC 9. Questions with pictures or unclear text are left out. Papers without marked answers go through Gemini as before.
- Previous papers page: a wide "Take test" button on every paper test and on the 5 pattern tests; when loading fails it says so and offers Retry (before, it said the board had no papers).
- Learn: every topic says "Full lesson · N pages" or "Short notes · full lesson coming", full lessons first. The number is `lessonPages` on the topic, kept up to date when a lesson is published.
- Lessons: "Page 1 of 10" opens a list of all pages, and a large Next button stays at the bottom of the screen. Mark as read and the topic test come on the last page.
- Importing a `pyq` list keeps the papers that already have a file or a test.

## 0.2.3 (2026-12-29)

- Fixed: full tests now count in Tests and Accuracy. Before, only topic tests did, so both stayed empty after full tests. Accuracy is right answers out of those attempted.
- New "My analysis" page (Me tab, and the Weak areas card, which did nothing before): section scores, weak topics from the last 5 full tests, and past tests. Tap a past test to see its analysis again.
- Full tests save their result per topic inside `sections`; no rule change. Tests saved before 0.2.3 are worked out from the question bank.

## 0.2.2 (2026-12-27)

- Broad topics are read chapter by chapter, like a book: chapter list, Next chapter, and audio through all chapters. Chapter 1 is the topic's own note and lists the others (`<topic>--c2`, `--c3` ...).
- Lesson writer: plans the chapters of every topic, then finishes one exam before the next (OSSC CGL, OSSSC CRE, Police SI, OCS, SSC CGL, CHSL, NTPC, IBPS PO).

## 0.2.1 (2026-12-27)

- Previous papers: a paper can be taken as a test in the app (`testSetId`, made by `pipeline/src/papers.js`). No website buttons on this page; exams whose board has no papers online show the full tests first.
- RRB NTPC and IBPS PO: exam guide and 5 full tests (pattern from general knowledge, not from an official notice).

## 0.2.0 (2026-12-27)

- Home: one simple screen. Tap one of the 8 job exams, then Lessons, Full test, Topic tests, Previous papers, Listen or Updates.
- School, 12th and entrance exams are hidden for now (`offeredCategories` in `content_providers.dart`); saved data is kept.
- Previous papers and notices open as PDFs inside the app, including OSSSC/OUSSSC notices that sit behind a page button (`page#pdf=<notice text>`).
- Updates: summary, date, PDF, then Apply.
- Listen: lessons and questions read aloud one topic after another with the phone's own voice.
- Topics show every question set, each with "Start full test"; five numbered full tests per exam.
- Lessons can have pages (`# Title` starts a page); `content/PROMPT.md` now asks for full teaching, not summaries.
- Removed the "coming soon" daily test.

## Content, 2026-12-27 (evening)

- Previous papers: 60 official OCS papers (2015 to 2025) as direct PDFs; every link was tested and returned a PDF. OSSSC: 7 booklets listed, but the board's own download links are broken. OSSC, OUSSSC, SSC, RRB and IBPS: no official paper archive found.
- Updates: short summaries in English and Odia, plus the notice PDF, for SSC CGL, SSC CHSL, OSSC, OSSSC and Police SI. OSSSC and Police SI notices are scans: their summaries use the notice titles, not the full text.
- 66 waiting question sets for the job exams published (SSC CGL 28, IBPS PO 20, CHSL 12, RRB NTPC 6). 322 sets for parked exams stay in `content/inbox/`.
- RRB NTPC: near-repeat questions in 6 sets replaced.
- First full lesson: Percentage, 10 pages, English and Odia, in Police SI, OSSC CGL, SSC CHSL and RRB NTPC. All other lessons are still 300 to 400 word summaries.

## 0.12.34 — 2026-12-27 — 399 of the waiting third sets published
- **Published:** 399 sets (200 Odia, 199 English): CUET 52, CHSE 51, CBSE 12 50, CHSL 38, SSC CGL 38, JEE 34, CBSE Class 10 34, RRB NTPC 28, IBPS PO 26, NEET 26, OJEE 22. Each of these topics now has 3 sets in that language.
- **Still waiting in `content/inbox/` on the owner's PC:** 388 sets: OJEE 70, CBSE Class 10 56, CHSE 50, CUET 48, JEE 46, NEET 44, SSC CGL 28, IBPS PO 20, CHSL 12, CBSE 12 8, RRB NTPC 6. They are kept for the next day so the free daily limit is not used up for students.
- Five analogy sets (CHSL, SSC CGL, RRB NTPC) went live with 11 to 14 questions instead of 15, because the importer dropped 13 questions.
- The prepared clean-ups of older CBSE 12, CUET and RRB NTPC questions are still not applied.
- Checked: every waiting file against the app's question rules by script, and every published topic read back from the live database. No new facts were looked up.

## 0.12.33 — 2026-12-27 — CBSE 10, CUET, SSC, bank, CHSE, CBSE 12 and railway: the last 182 third sets written, not published
- **Published: 0.** The database's free daily limit was still used up (one test read answered 429), so nothing was imported and no live set changed.
- **Writing is finished:** with the waiting sets, all 11 exams have 3 sets per topic and language. Only the three current affairs topics (CHSL, SSC CGL, RRB NTPC) stay at one, on purpose.
- **Waiting in `content/inbox/` on the owner's PC:** 182 more sets, half English and half Odia: CBSE Class 10 56, CUET 36, SSC CGL 28, IBPS PO 20, CHSE 16, CHSL 12, CBSE 12 8, RRB NTPC 6. Together with the earlier ones 787 sets now wait to be published.
- Matching topics share the same questions. The four CBSE 10 overview chapters mostly reuse questions from the single chapters.
- Checked: every file by script (15 questions, four different options, right topic, repeats, same numbers in English and Odia). Calculated answers by script where a formula was given, the rest by reasoning while writing. No online look-ups and no second reading.

## 0.12.32 — 2026-12-27 — JEE, NEET, OJEE, CHSE and CUET: 206 third sets written, not published
- **Published: 0.** The database's free daily limit was still used up (one test read answered 429), so nothing was imported and no live set changed.
- **Waiting in `content/inbox/` on the owner's PC:** 206 more sets, half English and half Odia: OJEE 70, JEE 46, NEET 44, CHSE 34, CUET 12. Matching topics share the same questions. With the sets already waiting, JEE, NEET and OJEE reach 3 sets per topic and language.
- Still to write for 3 sets per topic and language: 182 (CBSE Class 10 56, CUET 36, SSC CGL 28, IBPS PO 20, CHSE 16, CHSL 12, CBSE 12 8, RRB NTPC 6).
- Checked: every file by script (15 questions, four different options, right topic, repeats, same numbers in English and Odia). Calculated answers by script where a formula was given, the rest by reasoning while writing. No online look-ups and no second reading.

## 0.12.31 — 2026-12-27 — CHSE, CBSE 12, CUET, JEE, NEET and OJEE: 232 third sets written, not published
- **Published: 0.** The database's free daily limit was used up, so nothing was imported and no live set changed.
- **Waiting in `content/inbox/` on the owner's PC:** 232 sets, half English and half Odia: CHSE 50, CBSE 12 50, CUET 50, JEE 34, NEET 26, OJEE 22. Topics: eight physics chapters, all ten maths chapters and seven biology chapters of class 12, plus rotation, gravitation and kinetic theory for JEE and NEET. Matching topics share the same questions.
- **Clean-up prepared, not applied:** Odia explanations for four CUET English sets, four near-repeat economics questions replaced in CBSE 12 and CUET (both languages), and a 15th question for two English sets on balance of payments and open economy.
- Still to write for 3 sets per topic and language: 266 (OJEE 70, CHSE 50, CUET 48, JEE 46, NEET 44, CBSE 12 8).
- Checked: every file by script (15 questions, valid answer, no repeated options, right topic). Calculated answers by script where a formula was given, the rest by reasoning while writing. One online look-up only, and no second reading.

## 0.12.30 — 2026-12-27 — SSC, railway, bank and CBSE 10: 164 third sets written, not published
- **Published: 0.** The database's free daily limit was used up, so nothing was imported and no live set changed.
- **Waiting** in `content/inbox/` on the owner's PC (English + Odia): CHSL 38, SSC CGL 38, CBSE Class 10 34, RRB NTPC 28, IBPS PO 26.
- **Still to write** to reach 3 sets per topic and language: CBSE Class 10 56, SSC CGL 28, IBPS PO 20, CHSL 12, RRB NTPC 6. Current affairs is not counted.
- Many of the waiting sets reuse matching questions from other exams (for example BSE Class 10 for CBSE 10). Anything close to a question already in the same exam was left out.
- Clean-up of near-repeats in three RRB NTPC topics, and the missing 15th art and culture question, is prepared as a script but not yet run.
- Checked: file format, answer key and repeats by script. No facts were looked up online and there was no second reading.

## 0.12.29 — 2026-12-26 — Scheduled fill, part 3: 139 more sets
- English + Odia: IBPS PO 14 + 14, CHSE 14 + 13, CBSE 12 11 + 11, CUET 11 + 11, JEE 9 + 9, NEET 9 + 9, OJEE 2 + 2. Every topic in the 11 exams, except current affairs and textbook lessons, now has at least two sets per language.
- Third sets: organic, physical and coordination chemistry and biomolecules, shared by CHSE, CBSE 12, CUET, NEET and JEE where the topic exists; electrochemistry and biochemistry also in OJEE.
- Stopped because Firestore answered "Quota exceeded" (429), most likely the free daily limit. Three finished sets wait in `content/inbox/` on the owner's PC (haloalkanes: CHSE Odia, CUET English and Odia); the next import publishes them.
- Still missing to 3 sets per topic and language: 777 (CHSE 99, CUET 98, OJEE 92, CBSE 10 90, JEE 78, NEET 68, SSC CGL 66, CBSE 12 56, CHSL 50, IBPS PO 46, RRB NTPC 34), plus 68 for topics that stay empty.
- Checked: calculated answers by script where a formula was given, the rest by reasoning while writing. No facts were looked up online and there was no second reading.

## 0.12.28 — 2026-12-26 — Scheduled fill, part 2: 64 more sets
- Per language, English and Odia: JEE 9, NEET 9, OJEE 14. JEE, NEET and OJEE now have at least two sets in every topic; motion, laws of motion, thermodynamics and atomic structure have three in JEE and NEET.
- Checked like part 1: calculations by script, the rest by reasoning. No online look-ups, no second reading.
- Still missing to 3 sets per topic and language: OJEE 96, JEE 98, NEET 88, CBSE Class 10 90.

## 0.12.27 — 2026-12-26 — SSC, railway and bank exams: 180 more sets
- English and Odia: IBPS PO 70 sets, SSC CGL 46, RRB NTPC 34, CHSL 30. CGL statistics and all NTPC topics except current affairs now have at least 2 sets.
- IBPS PO reasoning and data interpretation sets were made and solved by script (each puzzle has exactly one solution). Maths and English sets are shared between exams where the topic matches.
- Still missing to 3 sets per topic and language: 254 (IBPS PO 80, SSC CGL 72, CHSL 56, RRB NTPC 46), 20 of them current affairs.
- Checked: calculated answers by script. English, general awareness and statement questions only while writing: no facts were looked up online and there was no second reading.

## 0.12.26 — 2026-12-26 — CHSE, CBSE 12 and CUET: 104 more second sets
- English and Odia: CUET 58 (economics, accountancy, aptitude, English), CHSE 24 (information technology, English), CBSE 12 22 (economics, English).
- The scheduled run wrote economics for CBSE 12 and CUET at the same time, so those shared topics now have three sets with some near-repeat questions, not yet cleaned up.
- Still missing to 3 sets per topic and language: CHSE 128, CUET 122, CBSE 12 80; 48 of these are textbook lessons and current affairs that stay empty.
- Checked: calculated answers by script where a formula was given, the rest by reasoning while writing. No facts were looked up online and there was no second reading. In four CUET English topics the Odia version has English explanations.

## 0.12.25 — 2026-12-26 — Scheduled fill: 410 more sets
- Same number in English and Odia. Per language: CBSE Class 10 45 (second sets for every topic), NEET 28, JEE 27, CBSE 12 27, CUET 26, OJEE 25, CHSE 20, RRB NTPC 5, CHSL 1, CGL 1. Matching topics share the same questions.
- Checked: most calculated answers by script, the rest by reasoning while writing. No facts were looked up online and there was no second reading.
- Two other sessions filled some of the same topics at the same time. Result: about 31 near-repeat questions across those English sets (CBSE 12 and CUET economics, RRB NTPC), 4 sets per language instead of 3 in RRB NTPC relationships and analytical reasoning, and 3 English sets with 14 questions (CBSE 12 balance of payments, CUET open economy, NTPC art and culture). Not yet cleaned up.
- Still missing to 3 sets per topic and language when this run stopped (18:38): 1,150, including current affairs and textbook lessons that stay empty.

## 0.12.24 — 2026-12-26 — SSC, railway and bank exams: 206 more sets
- Second sets, English and Odia: CHSL 37 topics, SSC CGL 39, RRB NTPC 19, IBPS PO 4. Third sets: IBPS PO 4. Matching topics share the same questions across CHSL, CGL and NTPC.
- IBPS PO inequality, quadratic equations, number series and simplification sets were made and solved by script.
- Still missing to 3 sets per topic and language: 434 (IBPS PO 150, SSC CGL 118, CHSL 86, RRB NTPC 80), 20 of them current affairs.
- Checked: most numerical answers by script; English, reasoning and general awareness answers only while writing. No facts were looked up online and there was no second reading.

## 0.12.23 — 2026-12-26 — School and entrance exams: 258 more sets
- First sets: CUET literary passages (own passages), match the following, static general knowledge; CHSE Odia creative writing, essay and grammar.
- Shared physics (12th standard, all chapters), chemistry (10 chapters) and maths (4 chapters) second sets in CHSE, CBSE 12, JEE, NEET, OJEE and CUET where the topic exists; optics also got a third set. Questions an exam already had were left out by script.
- Still missing to 3 sets per topic and language: 1,314 (CHSE 222, CUET 238, CBSE 10 180, JEE 170, NEET 162, OJEE 174, CBSE 12 168).
- Checked: most numerical answers by script, the rest by reasoning while writing. The new sets have not had a second reading, and no facts were looked up online.

## 0.12.22 — 2026-12-26 — Answer check of the five launch exams, part 2
- Read in full so far: 210 of 1,267 sets. Another 60 Odia sets were read except for 256 questions matched to English by numbers and key only. 997 have had the scripts only.
- This part: Odia reasoning (except OCS decision making), English economy, polity, law, environment, climate and public policy sets, Odia economy, law and environment sets of the three job exams, and English Class 10 progressions, probability, statistics and trigonometry.
- Wrong keys found: 0. Ten questions reworded: MGNREGA social audit and unemployment allowance (Act replaced on 1 July 2026), maternity leave (Act replaced by the Code on Social Security), hit-and-run section 106(2) of the BNS (not yet in force), and one unclear Odia day question.

## 0.12.21 — 2026-12-26 — Answer check of the five launch exams, part 1
- All 1,267 sets of BSE 10, OSSC CGL, OSSSC CRE, Police SI and OCS went through scripts (duplicate options, missing explanation, key against explanation, same question with different keys, Odia against English keys). 90 sets were also read in full; 1,177 have had the scripts only.
- Wrong keys fixed: 2 (OSSSC directions en-2 #9, OSSC CGL economy of Odisha en-2 #3).
- 27 more questions reworded or updated: MGNREGA 100 days now names the 2005 Act (replaced on 1 July 2026, 125 days), GDP base year, core industries (nine since July 2026), Odisha coastline, PM SVANidhi, BSKY, and unclear coding, series, analogy and syllogism questions. Copies in SSC CHSL and IBPS PO were changed too.
- Not confirmed: what the current BSE textbook says on MGNREGA; the gazette text on the 330-day insolvency limit (legal summaries say it is unchanged).

## 0.12.20 — 2026-12-26 — Permanent app ID, release signing fix
- App ID is now `in.prepodisha.app` (owner decision), registered in the dev Firebase project with the DEV key fingerprints.
- Fixed: release builds were always signed with the DEV key, even with an upload key configured. They now use the upload key when present, and the release workflow fails if the bundle is not signed with it. Not yet run with a real upload key.
- The new test APK installs next to older ones (different ID); uninstall the old app.

## 0.12.20 — 2026-12-26 — Copied sets re-checked, wrong answers fixed; first second sets
- **Re-check:** all questions in the whole sets that part 2 copied between exams were read in English and Odia, except the CBSE Class 10 ones copied from BSE Class 10 (read in English in part 2; their Odia was not re-read).
- **Fixed in live sets (48 questions in 18 sets, ids and option order kept):** 34 wrong keys in sentence rearrangement (17 in IBPS PO, and the same 17 in the SSC CGL sets they came from); 1 wrong key in direction sense (IBPS PO, OSSC CGL); small finance bank priority-sector target 75% to 60% (IBPS PO, OCS); MGNREGA question put in the past tense with the 125-day law noted (IBPS PO); an ambiguous Chilika rearrangement option (CUET, CHSL); an Odia spelling (4 vector sets).
- 12 new sets (6 EN + 6 OR, 180 Q live, 0 dropped): first sets for CUET company financial statements and computerised accounting; second sets for percentage and time and work in SSC CHSL and RRB NTPC (the two exams share them). 60 different questions, all new, each in both languages.
- Checks: numeric answers in the new sets were compared with a formula by script or worked by hand; accounting facts were written from knowledge.
- Known, not fixed: older sets in other exams still say MGNREGA "guarantees" 100 days. It was replaced on 1 July 2026 by the VB-G RAM G Act (125 days).

## 0.12.19 — 2026-12-26 — First sets for seven exams, part 3
- 138 new sets (69 EN + 69 OR, 2,070 Q live, 0 duplicate drops), same number in each language: CUET 17, OJEE 15, IBPS PO 11, CBSE Class 12 10, CHSE +2 Science 10, NEET 5, JEE Main 1.
- OJEE, NEET and JEE Main now have a set in every topic. Still without one: CUET 6, CHSE 7, CBSE 12 2, IBPS PO 1 and RRB NTPC 1. Most of these are textbook-based literature topics or current affairs.
- **Shared sets:** 842 different questions were written, each in English and Odia. CBSE 12 and CUET share six economics sets; CBSE 12 and CHSE share report writing; OJEE and NEET share three biology sets. The NEET sets on diversity and structural organisation and the CUET set on current challenges are built mostly from questions in the OJEE and CBSE 12 sets.
- Checks: IBPS PO inequality, quadratic, simplification and input-output answers were computed by script. All other answers, including the accountancy and economics sums, were worked out by hand or written from knowledge and not looked up. The scheme limits and banking rules in IBPS PO are the ones most worth a spot check, because they can change.

## 0.12.18 — 2026-12-26 — First sets for nine exams, part 2
- 369 new sets (184 EN + 185 OR, 5,532 Q live, 3 duplicate drops), as EN / OR: CBSE Class 10 40 / 41, JEE Main 39 / 39, NEET 26 / 26, OJEE 24 / 24, IBPS PO 19 / 19, CUET 14 / 14, CHSE +2 Science 13 / 13, CBSE Class 12 7 / 7, RRB NTPC 2 / 2.
- CBSE Class 10 now has a set in every topic. Still without one: JEE Main 1 topic, RRB NTPC 1 (current events), NEET 5, IBPS PO 12, CBSE 12 12, OJEE 15, CHSE 17, CUET 23.
- **Shared and reused:** about 750 questions are new; the rest are copies. CBSE 10 reuses many BSE Class 10 questions, and its four broad social science topics repeat questions from its own chapter topics. JEE Main and NEET share most physics and chemistry sets. IBPS PO, CUET general test and CHSE English/IT sets are copies of SSC, OSSC and OCS sets, so IBPS PO is easier than the real exam.
- Checks: a script compared the marked answer with a formula for 274 of the new questions; other new ones were written from knowledge and not looked up. Reused CBSE 10 questions were re-read in English. The 32 topics filled with whole copied sets were only sampled, not re-checked in full.
- Two sets do not fit their topic exactly: an extra OJEE three-dimensional geometry set also has vector questions, and the IBPS number series set also has analogies.

## 0.12.17 — 2026-12-25 — First sets for ten more exams
- 387 new sets (192 EN + 195 OR, 5,743 Q live, 2 duplicate drops), as EN / OR: CHSL 7 / 10, RRB NTPC 27 / 27, CHSE +2 Science 35 / 35, OJEE 11 / 11, CBSE Class 10 4 / 4, CBSE Class 12 34 / 34, CUET 34 / 34, NEET 19 / 19, JEE Main 11 / 11, IBPS PO 10 / 10.
- **Shared sets:** only 1,015 different questions were written, each in English and Odia. Exams with the same syllabus topic got the same set (e.g. electrostatics in CHSE, CBSE 12, CUET and NEET), so a student preparing for two of them will see repeats. JEE Main, NEET and IBPS PO sets are therefore closer to class 12 / SSC level than to those exams' hardest questions.
- CHSL now has a set in every topic. RRB NTPC lacks only current events, statement and conclusion, and maps and graphs. Second sets were not started.
- Alcohols/phenols/ethers and aldehydes/ketones/acids have 10 questions per set, not 15 (CHSE, CBSE 12, CUET).
- Checks: a script compared the marked answer with a formula for 386 of the 1,015 questions. The rest, including all history, polity, biology and most chemistry facts, were written from knowledge and not looked up in a source.

## 0.12.17 — 2026-12-25 — SSC mock tests; five unreadable sets repaired
- SSC CGL and SSC CHSL now have an exam guide and a Tier-I mock (100 Q, 60 min, -0.50), taken from the official 2026 notices on ssc.gov.in. The real exam's 15-minute timer per subject is shown as a note; the app uses one 60-minute timer.
- Fixed live data: 5 EN sets patched by hand on 2026-12-14 had no question ids, so the app could not open them (english-grammar en-1 for OSSC CGL and Police SI, grammar-and-usage en-1 for OSSSC, grammar en-1 for BSE, blood-relations en-1 for OSSC CGL). Added ids q1-q15 only.
- Checked with the app's own core code against live data: 1,494 of 1,494 sets readable, no dead links, and full mocks build in EN and OR for all 7 exams that have a guide.
- CI: rules job now uses fixed versions (firebase-tools 15.39.0, firebase 12.19.0, rules-unit-testing 5.0.2). It failed on 2026-12-18 although the rules had not changed; the log was not readable, so the exact cause is unconfirmed.
- Still without a guide or mock: CBSE 10, CBSE 12, CHSE +2 Science, CUET, JEE Main, NEET, OJEE, IBPS PO, RRB NTPC (too few questions yet).

## 0.12.16 — 2026-12-24 — OCS complete; all five target exams at 3 sets per language
- 46 new OCS sets (22 EN + 24 OR, +690 Q, 0 duplicate drops): third sets for all CSAT, economy, environment and science, and geography topics.
- Class 10, OSSC CGL, OSSSC CRE, Police SI and OCS now have 3 EN and 3 OR sets in every topic; `gap.mjs` lists no gaps.
- Except for basic numeracy and physical geography (OR only), the English and Odia third sets of a topic carry the same questions, one a translation of the other.
- Checks: numeric and reasoning answers were worked out by hand, not by script; fact questions were written from knowledge and not looked up in a source.
- Known overlap: a few third-set questions repeat a point from another topic or an older set, e.g. "students between Anil and Bina" in logical reasoning matches one in the analytical ability hard set. The importer checks duplicates only within a topic.

## 0.12.15 — 2026-12-24 — OSSSC CRE and Police SI complete at 3 per language; OCS polity and history
- 115 new sets (55 EN + 60 OR, +1,722 Q, 3 duplicate drops): OSSSC CRE 10 EN + 10 OR, Police SI 33 EN + 36 OR, OCS 12 EN + 14 OR.
- OSSSC CRE and Police SI: every topic now has 3 sets per language. With Class 10 and OSSC CGL, four of the five target exams are complete.
- OCS: third sets for all polity and history topics. Still missing 22 EN + 24 OR: all CSAT, economy, environment and science, and geography topics (basic numeracy and physical geography need OR only).
- The English and Odia third sets of a topic mostly carry the same questions, one a translation of the other.
- Checks: syllogism answers were computed by script, and about half of the arithmetic and coding answers were script-checked. Law, polity, history and other fact questions were written from knowledge and not looked up in a source; the BNS, BNSS and BSA section numbers are the ones most worth a spot check.

## 0.12.14 — 2026-12-24 — OSSC CGL complete at 3 per language; most OSSSC CRE third sets
- 100 new sets (49 EN + 51 OR, +1,495 Q, 5 duplicate drops): OSSC CGL 29 EN + 28 OR, OSSSC CRE 20 EN + 23 OR.
- OSSC CGL: every topic now has 3 sets per language.
- OSSSC CRE: third sets for all general knowledge, computer and Odia language topics, and all arithmetic except data interpretation. Still at 2 per language (10): data interpretation, English grammar, vocabulary, reading comprehension, and the 6 reasoning topics.
- Still missing for 3 per topic (EN / OR): Class 10 0 / 0, OSSC 0 / 0, OSSSC 10 / 10, Police SI 33 / 36, OCS 34 / 38.
- The English and Odia third sets of a topic mostly carry the same questions, one a translation of the other. Answers were worked out by hand while writing, not recomputed by script.

## 0.12.13 — 2026-12-23 — Class 10 complete at 3 per language; OSSC maths and computer third sets
- 37 new sets (18 EN + 19 OR, +555 Q, 0 duplicate drops): Class 10 8 EN + 8 OR, OSSC CGL 10 EN + 11 OR.
- Class 10: third sets for the last 8 topics. All Class 10 topics now have 3 sets per language.
- OSSC CGL: third sets for number system, ratio and averages, profit and loss, interest, speed and distance, mensuration, algebra, time and work (OR only, EN had 3), MS Office, computer fundamentals, cyber security. Most arithmetic answers were recomputed by script before import.
- Still missing for 3 per topic (EN / OR): Class 10 0 / 0, OSSC 29 / 28, Police SI 33 / 36, OSSSC 30 / 33, OCS 34 / 38.
- Import note: file names given to `node src/local.js import` are resolved from `pipeline/`, so write `../content/inbox/<file>`.

## 0.12.12 — 2026-12-23 — Class 10 third sets, second run
- 74 new Class 10 sets (37 EN + 37 OR, +1,106 Q, 4 duplicate drops): third sets for 37 topics, covering the rest of physical science, all life science, all geography and economics, constructions, English grammar and writing, and 8 history and civics topics.
- Class 10 topics still at 2 per language (8): English reading comprehension, English prose and poetry, freedom movement in Odisha, formation of Odisha province, Directive Principles, Odia grammar, Odia literature, Odia essay and letter writing.
- Still missing for 3 per topic (EN / OR): Class 10 8 / 8, OSSC 39 / 39, Police SI 33 / 36, OSSSC 30 / 33, OCS 34 / 38.
- Known overlap: about 10 questions in the third "Life processes" sets cover the same points as the second sets of "Nutrition and respiration" and "Transportation and excretion". The importer checks duplicates only within a topic.

## 0.12.11 — 2026-12-23 — Two sets per language everywhere; Class 10 third sets
- Checked the answers of the 9 hard Police SI sets from commit 4783c12 (135 Q): no wrong answers found.
- 75 new sets (+1,123 Q, 2 duplicate drops): OSSC CGL 17 OR + 3 EN, OSSSC 12 OR + 4 EN, Police SI 6 OR + 3 EN, OCS 2 OR, Class 10 14 OR + 14 EN. Every topic of the five target exams now has at least 2 EN and 2 OR sets.
- Class 10 topics now at 3 per language: linear and quadratic equations, AP, probability, statistics, trigonometry, heights and distances, mensuration, similar triangles, circles and tangents, chords and arcs, electricity, light, metals and non-metals.
- Still missing for 3 per topic (EN / OR): Class 10 45 / 45, OSSC 39 / 39, Police SI 33 / 36, OSSSC 30 / 33, OCS 34 / 38.
- Import note: an Odia question that is only a formula is rejected; add Odia words (e.g. "ମୂଲ୍ୟ ନିର୍ଣ୍ଣୟ କର:").

## 0.12.10 — 2026-12-22 — Hard OCS Odia sets complete; hard Police SI maths and reasoning
- Hard OR OCS sets for the 19 topics that had none: Constitution of India, judiciary, constitutional and statutory bodies, Panchayati Raj; science and technology, biology and health, ecology, general science; world, Indian, Odisha, physical, economic and human geography, climate and monsoon; modern India, history of Odisha, art and culture, post-independence India; economy of Odisha (+285 Q). Hard EN CSAT comprehension (+15 Q). Every OCS topic now has a hard set in both languages.
- Hard OR Police SI maths: number system, ratio, profit and loss, interest, mensuration, speed-time-distance, data interpretation (+105 Q). Hard EN+OR Police SI coding-decoding, series and analogy, blood relations (+90 Q). Hard OR Police SI direction sense, syllogism, criminal law basics, Indian Constitution (+60 Q). Hard OR Police SI geography of India, computer basics, MS Office, internet and cyber security, everyday science, Indian economy, environment (+105 Q). Numeric and code answers were recomputed by script before import.
- Evening: hard EN Police SI geography of India, everyday science, computer basics, Odisha history and culture, English grammar (3 duplicate drops); hard OR Police SI Odisha history and culture, Indian history, geography of Odisha, logical deduction (+132 Q). Hard OR OSSC CGL Indian history, polity, economy, geography, general science, environment, world geography, art and culture (+120 Q).
- Class 10 (BSE): second sets for all 59 topics in both languages: 52 OR + 29 EN sets (+1,212 Q, 3 duplicate drops). Class 10 now has 118 EN + 118 OR sets, 3,502 Q; the 3-per-topic target still needs 59 EN + 59 OR.
- Correct OR sets added for OCS Indian Geography (or-3) and Police SI Geography of India (or-3) (+30 Q).
- Known issue: the first OR sets (or-1, 2026-12-14) of those two topics hold Odisha geography questions and are still published. The pipeline has no unpublish; turn off "Published" for them in the admin set editor.

## 0.12.9 — 2026-12-20 — Hard OCS sets
- Hard EN OCS sets: CSAT data interpretation, analytical ability; Union executive; ancient India (1 duplicate drop) (+59 Q). Hard EN medieval India, world history, fundamental rights and duties, Parliament and state legislature (1 duplicate drop) (+59 Q). Hard EN budget and fiscal policy (1 duplicate drop), climate change, world geography (+44 Q). Hard EN Indian art and culture, post-independence India (1 duplicate drop), constitutional and statutory bodies, science and technology (+59 Q). Hard EN biology and health, Indian geography, Panchayati Raj, economic and human geography (4 duplicate drops) (+56 Q). Hard EN physical geography, climate and monsoon, planning, agriculture and industry (3 duplicate drops) (+57 Q). Hard EN history of Odisha, Constitution of India, poverty and social sector, public policy and rights (2 duplicate drops) (+58 Q). Hard EN economy of Odisha, decision-making (+30 Q). Every OCS topic except interpersonal skills now has a hard EN set. Hard OR CSAT data interpretation and analytical ability (+30 Q); hard OR Union executive, ancient India, medieval India, fundamental rights, Parliament, world history, budget and fiscal policy, climate change (1 duplicate drop) (+119 Q).

## 0.12.8 — 2026-12-19 — More OSSSC CRE sets
- Sets: OSSSC hard EN time-speed-distance, mensuration, vocabulary (1 duplicate drop); medium EN cyber security (+59 Q). Hard OR time-speed-distance, medium OR cyber security (1 duplicate drop) (+29 Q). Hard EN data interpretation (tables, budget, class strength) and syllogism (+30 Q). Hard EN Indian history, medium EN environment and ecology (2 duplicate drops) (+28 Q). Midday: hard EN Indian geography, culture of Odisha, seating arrangement/puzzles; hard OR percentage, average (+75 Q). Hard OR time and work, mensuration; hard EN MS Office and internet (+45 Q). Hard OR Indian polity, general science, coding-decoding (+45 Q). Hard OR blood relations and directions, series and analogy (+30 Q). Hard OR geography of Odisha (1 duplicate drop), syllogism (+29 Q). Hard OR Indian economy, computer basics (+30 Q). Hard OR data interpretation (table, budget, sales) (+15 Q). OSSSC now has a hard set in both languages for most topics. Evening: hard OR Police SI criminal procedure (BNSS), evidence law (BSA), human rights, police organisation and ethics (+60 Q). Hard EN BSE physical features of India, climate of India (EN+OR; 3 duplicate drops) (+57 Q). Hard EN BSE water resources, minerals and energy resources (1 duplicate drop) (+29 Q). Night: OSSC CGL hard OR mensuration, algebra, geometry-trigonometry, computer fundamentals; hard EN+OR cyber security, bar/line-graph DI and statement-conclusion; hard OR history and culture of Odisha (+165 Q).

## 0.12.7 — 2026-12-19 — More CHSL sets
- 2026-12-19 evening: CHSL sentence/paragraph rearrangement and reading comprehension (EN+OR; passage repeated in each question so it works in mocks) (+60 Q). Only current events (time-sensitive) left without sets for CHSL.
- Sets: CHSL percentage (EN+OR), Indian polity (EN+OR), time and work, coding-decoding, synonyms/antonyms/spellings, number system, geography, analogy/classification (EN; 5 duplicate-text drops) (+145 Q). Each set mixes easy/medium/hard.

## 0.12.6 — 2026-12-18 — CHSL notes and first sets
- Notes (EN+OR) for 36 SSC CHSL topics: 35 adapted from the matching SSC CGL notes, 1 new (statistical charts and probability). CHSL now has notes for every topic except current events.
- Sets: CHSL Windows/MS Office (EN+OR), internet/e-mail/e-banking (EN+OR), networking and cyber security (EN+OR), spot the error (EN); SSC CGL time series and index numbers (OR) (+120 Q). Every SSC CGL topic except current events now has EN and OR sets.

## 0.12.5 — 2026-12-18 — Last missing notes; first SSC CGL hard sets
- Pipeline: import now shuffles each question's options deterministically (seeded by question text; 'all of the above' questions left as written), so the answer is not always in one slot (bank so far: A 25%, B 41%, C 21%, D 12%). The 14 sets added today were re-shuffled in place; older sets unchanged to keep saved attempts valid. Afternoon: SSC CGL critical thinking (EN, hard) and emotional/social intelligence (EN, medium) (+30 Q). Pipeline tests 33.
- Midday: SSC CGL first sets for open slots: hard EN coding-decoding, hard OR number series, hard OR analogy/classification, medium OR reading comprehension (57 Q after 3 duplicate drops); then hard EN syllogism/Venn, hard EN symbolic operations, hard OR coding-decoding (+45 Q). Hard OR blood relations and directions, series and analogy (+30 Q). Hard OR geography of Odisha (1 duplicate drop), syllogism (+29 Q). Hard OR Indian economy, computer basics (+30 Q). Hard OR data interpretation (table, budget, sales) (+15 Q). OSSSC now has a hard set in both languages for most topics. Then hard OR syllogism/Venn and symbolic operations (+30 Q). Then hard EN+OR word building and dictionary order, space visualisation (cube painting, dice, mirror clocks, paper folding) (+60 Q). Only SSC current events (time-sensitive) has no set. Evening: notes (EN+OR) for SSC CGL coding-decoding, Venn/syllogism, symbolic operations, space visualisation, word building, critical thinking, emotional intelligence, reading comprehension; then 22 more SSC CGL topics (16 adapted from matching OSSC/OSSSC/OCS notes: polity, economy, science, computer topics, arithmetic, mensuration, DI; 6 new: ratio and partnership, mixture and alligation, algebra and surds, geometry, trigonometry, India and neighbours). Target exams have full note coverage; remaining gaps are SSC current events, SSC Statistics paper II and the secondary exams (JEE, NEET, CUET, CBSE, IBPS, OJEE, CHSL). Sets: SSC CGL algebra and surds (EN+OR), critical thinking (OR), emotional intelligence (OR) (+60 Q); geometry and trigonometry/heights (EN+OR) (+60 Q); mensuration and number system (EN+OR) (+60 Q); DI and statistics (EN+OR) (+30 Q); percentage, ratio and partnership (EN+OR) (+60 Q); averages, simple and compound interest (EN+OR) (+60 Q); profit-loss-discount, mixture and alligation (EN+OR) (+60 Q); time-distance, time-work (EN+OR) (+60 Q). Every SSC CGL Paper I topic except current events now has EN and OR sets. Notes (EN+OR) for all 8 SSC Statistics Paper II topics; EN sets for data collection, central tendency/dispersion, moments/skewness/kurtosis, correlation/regression, probability, sampling and inference, ANOVA, time series and index numbers (+120 Q); OR sets for central tendency/dispersion and probability (+30 Q).
- Notes (EN+OR) for Police SI criminal procedure (CrPC/BNSS) and evidence law (Evidence Act/BSA), SSC CGL spot the error and cloze; notesNeeded is now empty. SSC CGL EN sets: hard history, polity, geography, economy, analogy, series; medium general science (+105 Q).

## 0.12.4 — 2026-12-18 — More hard Police SI sets
- 9 hard EN Police SI sets (131 Q after duplicate drops): Indian history and freedom struggle, geography of Odisha, Indian economy, environment, internet and cyber security, logical deduction, MS Office, English vocabulary, police organisation and ethics. Hard OR SI percentage, time and work (30 Q). Hard EN OSSC algebra, geometry and trigonometry, DI tables (44 Q); art and culture of India, economy of Odisha, internet/email/networking (45 Q).

## 0.12.3 — 2026-12-17 — Sets for new book-chapter topics
- 198 medium sets (2,970 Q, EN+OR, mixed easy/hard per question) for chapters that had none: OSSC algebra, geometry and trigonometry, art and culture of India, economy of Odisha, non-verbal reasoning, statement and conclusion; OSSSC percentage, average, time-speed-distance, mensuration, data interpretation, cyber security, Indian history, Indian geography, culture of Odisha, environment, syllogism, seating arrangement, non-verbal reasoning; OCS CSAT data interpretation, analytical ability, decision-making, interpersonal skills; OCS planning and economic development, money and banking, budget and fiscal policy, poverty and social sector, agriculture and industry, climate change, science and technology, biology and health, world geography, economic and human geography, climate and monsoon, Indian art and culture, post-independence India, world history, fundamental rights and duties, Union executive, judiciary, constitutional and statutory bodies, public policy and rights; Police SI MS Office, internet and cyber security, Indian history and freedom struggle, geography of Odisha, Indian economy, environment, English vocabulary, reading comprehension, BNS basics, criminal procedure, evidence law, police organisation and ethics, number system, ratio and proportion, profit and loss, interest, time and work, mensuration, coding-decoding, blood relations, direction sense, series and analogy, syllogism; BSE 10 physical features, climate, soils and vegetation, water resources, minerals and energy, population, sectors of the economy, globalisation and consumer rights, revolt of 1857, Gandhian era, formation of Odisha province, fundamental rights and duties, directive principles, Union and state government, local self-government, India and the UN, reproduction, natural resources, nutrition and respiration, transport and excretion, carbon compounds, periodic classification, human eye, magnetic effects of current, sources of energy, heights and distances, circle theorems, constructions, English reading and literary devices, Odia essay and letter writing. Every chapter of the 5 target exams now has at least one EN and one OR set. Then 6 hard OR sets (90 Q) for OSSC number system, percentage, ratio and averages, profit and loss, interest, time and work. OCS notes (+8) committed. Morning batch (285 Q): hard OR OSSSC number system, ratio, interest; OCS numeracy, logical reasoning; SI average. Hard EN SI BNSS procedure, BSA evidence, BNS; OCS judiciary, money and banking, Odisha geography. Easy EN OSSSC percentage, average, polity. Midday: OCS notes (EN+OR) for climate change, science and technology, biology and health, data interpretation (notes now cover every syllabus topic); first easy OR sets (BSE statistics, OSSC percentage, SI average and coding-decoding, OCS constitution, OSSSC profit and loss, history of Odisha); first hard OR BSE sets (trigonometry, electricity); hard OR SI BNS; easy EN OCS physical geography; easy OR OSSC time-speed-distance, hard OR BSE quadratic equations (+224 Q). Evening: hard EN Police SI number system, ratio, profit-loss, interest, time-work, mensuration, direction sense, syllogism; hard EN BSE carbon compounds, periodic classification, magnetic effects, sources of energy (+177 Q after 3 duplicate drops). Easy EN BSE revolt of 1857, Gandhian era, formation of Odisha province, fundamental rights and duties, Union and state government, local self-government (+82 Q). Easy EN OSSC history and culture of Odisha, world geography, environment, English grammar, vocabulary, analogy and classification (+84 Q).

## 0.12.2 — 2026-12-16 — Easy sets + more hard sets
- 18 easy sets (first easy questions in the bank, 260 Q): OSSC percentage, time and work, coding-decoding, computer, geography; OSSSC number system, profit/loss, science; Police SI everyday science, verbal reasoning, geography, average, Odisha culture; BSE mensuration, AP, probability, our environment; OCS basic numeracy.
- Night batch (90 Q, hard): OSSC syllogism, number/letter series, seating arrangement and puzzles, pie charts; OSSSC blood relations and directions; Police SI criminal law (BNS/BNSS/BSA). Easy (47 Q after duplicate drops): BSE statistics, chemical reactions; OCS Panchayati Raj; OSSC MS Office. Hard BSE linear equations (15 Q).
- Evening batches (188 Q): easy BSE light, freedom struggle; OCS constitution, Indian geography; SI computer; OSSC economy; hard OSSC blood relations, SI human rights, BSE similar triangles; OSSSC easy grammar, hard series/analogy, coding-decoding; easy OCS history of Odisha, BSE life processes.
- 12 hard sets (178 Q): OSSC general science, polity, history of India; OSSSC Odisha history, Odisha geography, economy; Police SI constitution; OCS modern India, economy, ecology, general science; BSE acids/bases.

## 0.12.1 — 2026-12-16 — Hard question sets
- 11 new hard sets (164 questions, EN): OSSC CGL profit/loss, interest, time and work, mensuration, direction sense; Police SI percentage, data interpretation; OSSSC ratio and proportion, number system; BSE trigonometry, electricity.

## 0.12.0 — 2026-12-15 — Release package
- Release signing with the Play upload key (key.properties or env; DEV fallback), `app/tool/make_upload_key.ps1`, manual workflow "Release bundle" (signed `.aab`).
- Privacy policy + terms (EN, Odia summary) live on Firebase Hosting; links in Settings.
- Account deletion (Play policy): Settings → Delete my account → `deletionRequests/{uid}` (rules + tests) → daily run `node src/local.js deletions` removes Firestore data and the Auth account.
- Store kit: listing EN/OR, data-safety answers, 4 screenshots from real app screens, 512 px icon (`docs/store/`), `docs/RELEASE.md` (production Firebase plan, Play checklist, phone checks). Tests: app 65, pipeline 29, rules 69.

## 0.11.2 — 2026-12-15 — Integration test
- `app/test/student_journey_test.dart`: one end-to-end run of the real app widgets (in-memory backends, runs in CI): language → Google sign-in → age → goal exam → today's plan → notes → mark read → topic test (attempt saved, progress + weak topic) → full mock (graded, saved) → Practice → Ask a doubt. App tests 64.
- Not covered: real Firebase/Play/AdMob on a phone (manual check list in `docs/RELEASE.md`).

## 0.11.1 — 2026-12-15 — Security review
- `docs/SECURITY.md`: rules, app, admin, pipeline and repo reviewed. Fixed: doubt rate limit (1/min, rules + tests), prompt-injection guard for doubts in the daily run, Android backup off, admin HSTS/Permissions-Policy. Accepted risks listed (device-side premium and scores, consent verification, API-key restriction, App Check). Rules tests 68.

## 0.11.0 — 2026-12-15 — Subscriptions and ads (test mode)
- Google Play Billing (`in_app_purchase`): product `prepodisha_premium`, base plans monthly Rs 49 / yearly Rs 399; Premium screen (Profile → Premium), restore, pending state. Gating only once Play has the product: full mocks and pattern tests 2–5 need Premium (pattern test 1 free); notes, practice, calendar, doubts stay free.
- AdMob (`google_mobile_ads`) with Google's TEST app/banner ids; UMP consent before any ad; minors/unknown age: non-personalised, teen treatment, max rating PG; no ads for Premium. Banner on the Practice tab.
- Owner steps: `docs/OWNER_STEPS.md` (Play Console, subscription, AdMob). App tests 63.

## 0.10.0 — 2026-12-15 — Weak areas + Ask a doubt
- Weak topics: student flags a topic "I'm weak at this" (topic screen) + auto-detected (best score < 60%); shown in Practice → Weak areas with notes and topic test. `topicProgress.markedWeak`.
- Ask a doubt: `users/{uid}/doubts` (student writes; only the owner reads/deletes; students cannot write answers). The daily content run answers open doubts (`openDoubts` in status, kind `doubtAnswers`), labelled AI-written. Human experts: "coming soon" (owner decision pending).
- Tests: core 36, pipeline 28, rules 67, app 58.

## 0.9.0 — 2026-12-15 — Exam calendar + push notifications
- `examCalendar/{examId}`: notification / last date / exam / admit card / result, each with its own official https link. Pipeline kind `calendar` (27 tests); rules + tests (64).
- Push via FCM HTTP v1 from the local daily run with the Firebase CLI login (verified, free on Spark): new upcoming events on import; `node src/local.js remind` for "tomorrow" reminders. Topics `exam-<examId>-<en|or>`.
- App: Updates tab = calendar of goal exams (upcoming first, days left, source link); subscribes to goal-exam topics (Android 13 permission asked once). Core `calendar.dart` (34 tests), app tests 57.
- Data: no confirmed dates yet (official sites hide notice PDFs behind scripts); the daily run fills them via the browser.

## 0.8.0 — 2026-12-15 — Previous year papers
- `pyq/{examId}`: links to official papers/answer keys of the last 5 sittings (never copies; `not_published` / `not_found` shown honestly). Pipeline kind `pyq` accepts only https `*.gov.in`/`*.nic.in`/`*.ac.in` links (24 tests). Rules + tests (63).
- 5 fixed "previous-year pattern" tests per exam: same paper for everyone, distinct questions, built from the app's own bank, labelled "Not a real past paper" (core 33 tests).
- App: Practice → Previous papers screen; mock screen `?pattern=N` (app 54 tests).
- Data (live, checked 2026-12-15): official links found for OSSSC CRE-2023 keys (3), BSE HSC 2019 key, OSSC CGLRE-2025 (home page). Most other sittings `not_found`: official sites block automated access; the Monday content run retries.

## 0.7.1 — 2026-12-15 — Notes complete for target exams
- Notes (EN+OR): Police SI criminal law (BNS/BNSS/BSA), human rights, Odia grammar; BSE writing skills, Odia grammar, Odia literature; CBSE real numbers, polynomials, linear equations, AP (some reused from other exams).
- Sets (105 questions, difficulty-tagged): OSSC seating/puzzles (EN), Odia syllogism, blood relations, number/letter series; OSSSC Odia grammar, coding-decoding, series/analogy (Odia).
- Sets (165 more, difficulty-tagged): OSSC Odia coding-decoding and seating/puzzles; OCS Odia logical reasoning; OSSSC English Odia-literature; OSSSC Odia MS Office/internet, English grammar, vocabulary, blood relations/directions, Odia literature, English reading comprehension; OCS CSAT comprehension.
- Sets (270 more, difficulty-tagged): OCS Odisha economy (EN/OR), Odisha geography (EN), physical geography, ancient/medieval India, parliament, panchayati raj, comprehension (OR); OSSSC Odia grammar (EN), English RC (OR); Police SI percentage (EN), DI, criminal law, human rights, English grammar (OR), Odia grammar (EN/OR).
- Sets (585 more, difficulty-tagged): Police SI non-verbal (EN/OR), verbal reasoning, logical deduction (OR); BSE maths and science in Odia (14 topics), freedom movement, resources/agriculture, industries/transport, Odia literature, Odia grammar (EN/OR), English grammar (OR), writing skills (EN/OR). Every topic × language of the 5 target exams now has a set.

## 0.7.0 — 2026-12-15 — Exam guide, prep path, mock tests
- Core: `guide.dart` (ExamGuide, MockBlueprint), `mock.dart` (bank, blueprint assembly preferring unseen questions, session, negative-marking grading), `Difficulty` on questions/sets. Core tests 31.
- App: guide screen, prep path, mock screen (timer, auto-submit, palette, mark for review, results by section); home card + mock action. App tests 52.
- Content (live): guides + mock blueprints for OSSC CGL, OSSSC CRE, Police SI, BSE 10, OCS (patterns from recent notices, `officialSourceFound: false`); notes for Odia grammar (2 exams), Odia literature, non-verbal reasoning; 13 difficulty-tagged sets (195 questions, 6 Odia). Optional practice timer.
- Rules: `examGuides` (public read), `users/{uid}/mockAttempts`, `seenQuestions` (61 emulator tests). Pipeline kind `guide` + bank status (22 tests).

## 0.6.1 — 2026-12-14 — Content fill
- Syllabi (my outline, not checked against official notices): OSSSC CRE, Odisha Police SI, BSE Class 10, OCS.
- 106 notes (EN+OR) and 146 practice sets (52 in Odia) across OSSC CGL, OSSSC CRE, Police SI, BSE 10, OCS.
  Shared topics reuse OSSC notes/sets. Two live sets were patched in place (wrong/ambiguous question).
- Still missing: Odia grammar/literature, law topics, BSE geography and English writing, Odia sets for reasoning, DI and most BSE topics.

## 0.6.0 — 2026-12-14 — PrepOdisha v2
- Rebrand to PrepOdisha; new launcher icon; language/goals onboarding; 5-tab home; topic notes + progress + streak.
- Core `study.dart` (22 tests), rules for notes/topicProgress (53 tests, deployed), pipeline `notes` import (18 tests), app 48 tests.
- CI builds release split APKs; artifact `PrepOdisha-arm64-apk` (10.5 MB zipped, run #19 green).

## 0.5.1 — 2026-12-14 — Free content path
- Owner: free only. Content now generated by Claude Code on the owner's PC (Pro plan): `content/PROMPT.md`,
  `pipeline/src/local.js` (status/import), `rest_store.js` (Firestore REST with Firebase CLI login), shared `apply.js`.
- Paid API workflow is manual-only. Daily scheduled task `pariksha-sathi-daily-content` (11:00, PC must be on).
- Live import into exam-app-dev: 16 exams (4 per category), syllabi for OSSC CGL and CBSE Class 10 (published),
  sets: CBSE Quadratic Equations (EN, 15) and OSSC Percentage (Odia, 15). Pipeline tests 15/15.
- Syllabi marked `officialSourceFound: false`: official board sites could not be reached; sources are coaching sites.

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
