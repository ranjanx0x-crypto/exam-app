// Publishes practice papers written by Chakiri Sathi (not real previous papers).
// Usage, from pipeline/: node src/practice.js ../content/practice/<file>.json [more files]
import { readFileSync } from 'node:fs';
import { applyPractice } from './apply.js';
import { RestStore } from './rest_store.js';

const store = new RestStore({ projectId: process.env.FIREBASE_PROJECT_ID ?? 'exam-app-dev-7c0de' });
for (const f of process.argv.slice(2)) {
  const doc = JSON.parse(readFileSync(f, 'utf8'));
  const r = await applyPractice(store, doc, { aiGenerated: true, model: 'claude', runId: 'practice' });
  // Read back what the app will see.
  const listed = (await store.getDoc('pyq', doc.examId)).practice.find((p) => p.paperId === doc.paperId);
  const live = await Promise.all(Object.values(listed.sets).map((id) => store.getDoc('questionSets', id)));
  console.log(`LIVE ${doc.examId}: ${live.map((s) => `${s.language} ${s.published ? s.questions.length : 'hidden'}`).join(', ')} of ${r.questions}`);
}
