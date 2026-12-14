# content/

Free content path (owner decision 2026-12-14): Claude Code on the owner's PC (Claude Pro plan) writes content
files, `pipeline/src/local.js` validates and publishes them to Firestore with the Firebase CLI login.
No API key, no service-account key.

- `PROMPT.md`: instructions for each run (also used by the daily scheduled task).
- `inbox/`: files waiting to be imported (ignored by git).
- `imported/<date>/`: what was published (kept in git as a content backup).
- `failed/<date>/`: rejected files (ignored by git).

Manual run: open Claude Code in this repo and say "do a content run per content/PROMPT.md".
