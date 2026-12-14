# Automatic content pipeline (milestone 10)

## Default: free, Claude Code on the owner's PC

A daily scheduled Claude Code task on the owner's PC (Claude Pro plan) follows `content/PROMPT.md`:
`node pipeline/src/local.js status` → Claude writes JSON files to `content/inbox/` (with web research for
official syllabi) → `node pipeline/src/local.js import` validates and publishes via the Firebase CLI login.
Same rules as below (`pipeline/src/apply.js` is shared). No API key, no service-account key, no API bill.
Limits: the PC must be on; runs count against Pro usage limits.

## Optional: paid Claude API on GitHub Actions (manual only)

`.github/workflows/content-pipeline.yml` (Actions → Content pipeline → Run workflow). Each run:

1. **Exams:** fills each category (Odisha state, central govt, entrance, school boards) up to `EXAMS_PER_CATEGORY`
   with the most important exams, chosen by Claude. Created unpublished.
2. **Syllabus:** for every exam without subjects (including ones you add in the admin dashboard), Claude researches
   the official syllabus with web search, then structures it into subjects and topics (English + Odia).
   Source URLs are stored on each subject. The exam is published once it has a syllabus.
3. **Question sets:** for topic × language slots with the fewest sets, Claude writes MCQs. Each question is checked
   with the same rules as the app (2–6 unique options, valid answer), duplicates are dropped, and questions the model
   marks as not confident are dropped. Sets with enough questions are **published immediately** (owner decision).

Everything is tagged `aiGenerated`, `model`, `runId`. Run summaries go to `aiRuns/{runId}` (admins only) and to the
Actions run summary page.

Model: `claude-opus-5-5` with server-side refusal fallback. Cost cap per run: `MAX_USD_PER_RUN` (default $3,
estimated from token usage at list price, including $10 per 1,000 web searches). At the defaults a run publishes
up to 8 sets of 15 questions.

## One-time setup (owner)

Two GitHub repository secrets (repo → Settings → Secrets and variables → Actions → New repository secret):

1. `ANTHROPIC_API_KEY`
   - console.anthropic.com → sign up (separate from claude.ai) → Billing: add prepaid credit and set a monthly limit
     → API keys → Create key. Paste it straight into the GitHub secret; don't save it anywhere else.
2. `FIREBASE_SERVICE_ACCOUNT`
   - Firebase console → exam-app-dev → Project settings → Service accounts → Generate new private key → a JSON file
     downloads. Open it, copy all of it into the GitHub secret, then delete the file.
   - This key can read and write the whole dev database. Keep it only in GitHub secrets; revoke it in Google Cloud
     IAM if it ever leaks.

Then: Actions → Content pipeline → Run workflow (try **Dry run** first: it calls Claude but writes nothing).

## Limits (env vars, defaults)

| Var | Default | Meaning |
|---|---|---|
| `MAX_USD_PER_RUN` | 3 | Stop when estimated spend reaches this |
| `EXAMS_PER_CATEGORY` | 4 | Target exams per category |
| `MAX_NEW_EXAMS_PER_RUN` | 8 | |
| `MAX_SYLLABI_PER_RUN` | 3 | |
| `MAX_SETS_PER_RUN` | 8 | |
| `MAX_SETS_PER_TOPIC` | 5 | Per language |
| `QUESTIONS_PER_SET` | 15 | Requested from Claude |
| `MIN_QUESTIONS_PER_SET` | 8 | Publish only if at least this many pass checks |
| `LANGUAGES` | en,or | |
| `CLAUDE_MODEL` | claude-opus-5-5 | |

## Known risks

- Fully automatic publishing: a wrong answer can reach students before anyone sees it. To pull a batch, unpublish its
  sets in the admin dashboard (filter by `runId` in Firestore).
- Syllabi for exams without a findable official source are marked `officialSourceFound: false`.
- Odia quality depends on the model; spot-check regularly.
