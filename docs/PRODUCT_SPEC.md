# Product spec v2 (owner, 2026-12-14) — build this next

Goal: a commercial-grade, personalised exam-prep app. Current app is a generic browser; replace the student flow.

## 1. First launch (before anything else)
1. **Language picker**: ଓଡ଼ିଆ / English, big buttons (Odia first). Saved; changeable in Settings.
2. Sign in with Google.
3. Age step (existing) → parental consent if under 18 (existing).
4. **"What are you preparing for?"**: pick one or more exams, grouped by category
   (Odisha state: OSSC CGL, OSSSC RI/CRE, OCS, Odisha Police SI…; central; entrance; school boards).
5. Optional: exam date / target attempt, daily study time (30/60/90 min).
→ Home becomes personalised for the chosen exam(s).

## 2. Home (per goal exam)
- Today's plan card: "Today: 2 topics → study notes → topic test".
- Streak, progress % of syllabus, weak topics.
- Upcoming exam alert (next date for their exam).
- Quick actions: Study, Practice, Daily quiz, Mock test, Previous papers, Ask a doubt.

## 3. Study material (AI-written, per topic, EN + OR)
- Short notes, key points, examples, formulas/facts, memory tips; 5–10 min read.
- Written by Claude (Claude Code on owner's PC, free) and/or Gemini free API; validated, tagged aiGenerated.

## 4. Daily study plan
- Auto plan from syllabus + exam date + daily time: each day N topics.
- Flow: read notes → topic test on exactly those topics → results → weak areas updated.
- Missed days roll over.

## 5. Practice & tests
- Topic practice (exists), daily quiz (new questions daily), timed mock tests with negative marking
  in the real exam pattern, review wrong answers, bookmarks.

## 6. Weak areas & help
- Student marks topics "I'm weak at" (+ auto-detected from low scores) → extra practice + notes.
- "Ask a doubt": AI explanation first; escalate to a **human expert** (see open question 1).

## 7. Exam notifications
- Calendar of notifications/exam dates/admit cards/results for OSSC, OSSSC (RI etc.), OPSC, Odisha Police, SSC, RRB, IBPS, NTA…
- Push notifications (Firebase Cloud Messaging, free) for the student's goal exams.
- Data gathered daily by AI web research **from official sites only**, with source link shown;
  items without an official source are not published.

## 8. Previous year papers (PYQ)
- Question bank by exam/year, practice as full paper or by topic, with answers + explanations.
- Source must be **official released papers / answer keys** (see open question 2). AI must not invent PYQs.

## 9. Content engine
- Daily: new questions, notes for next topics, exam-calendar update, PYQ import from collected official PDFs.
- Engines: Claude Code (owner PC, Pro plan) + **Gemini free API** on GitHub Actions (runs without the PC).

## Added by Claude (recommended)
- Daily Odisha + national current affairs quiz (with sources).
- Leaderboard per exam, streaks, badges.
- Offline download of notes/sets.
- Performance analytics: accuracy by subject/topic, time per question, predicted score.
- Revision mode (spaced repetition of wrong answers).
- Share score card; referral.
- Premium (Rs 49/399): mocks, PYQ full papers, expert doubts; free: notes, daily quiz, topic practice.

## Open questions (owner)
1. **Experts**: who answers doubts? (your own teachers / hire tutors / AI only for now). Paid or free?
2. **PYQ source**: do you have the papers (PDF/books), or should AI collect official PDFs from board sites
   (only where officially published)?
3. Gemini API key: owner creates a free key at aistudio.google.com and adds it as GitHub secret `GEMINI_API_KEY`.
