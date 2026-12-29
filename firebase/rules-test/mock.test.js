// Rules tests: examGuides, users/{uid}/mockAttempts, users/{uid}/seenQuestions,
// and the bank query mocks use (published, free sets of one exam).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import {
  arrayUnion, collection, deleteDoc, doc, getDoc, getDocs, query, serverTimestamp, setDoc, Timestamp, updateDoc, where,
} from 'firebase/firestore';

let env;
before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-exam-app-mock',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});
after(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'examGuides/e'), { published: true, mock: { durationMinutes: 60 } });
    await setDoc(doc(db, 'examGuides/draft'), { published: false });
    await setDoc(doc(db, 'questionSets/e--t--en-1'), { examId: 'e', published: true, premium: false });
    await setDoc(doc(db, 'questionSets/e--t--en-2'), { examId: 'e', published: true, premium: true });
  });
});

const alice = () => env.authenticatedContext('alice').firestore();
const bob = () => env.authenticatedContext('bob').firestore();
const admin = () => env.authenticatedContext('admin', { admin: true }).firestore();
const anon = () => env.unauthenticatedContext().firestore();

describe('examGuides', () => {
  test('signed-in users read published guides; admins write', async () => {
    await assertSucceeds(getDoc(doc(alice(), 'examGuides/e')));
    await assertFails(getDoc(doc(alice(), 'examGuides/draft')));
    await assertFails(getDoc(doc(anon(), 'examGuides/e')));
    await assertFails(setDoc(doc(alice(), 'examGuides/x'), { published: true }));
    await assertSucceeds(setDoc(doc(admin(), 'examGuides/x'), { published: true }));
  });
});

describe('question bank query', () => {
  test('free published sets of one exam can be listed', async () => {
    const q = query(collection(alice(), 'questionSets'),
      where('examId', '==', 'e'), where('published', '==', true), where('premium', '==', false));
    const s = await assertSucceeds(getDocs(q));
    if (s.size !== 1) throw new Error(`expected 1, got ${s.size}`);
  });
  test('an unconstrained list is refused', async () => {
    await assertFails(getDocs(query(collection(alice(), 'questionSets'), where('examId', '==', 'e'))));
  });
});

const attempt = (over = {}) => ({
  examId: 'e',
  title: 'Mock 1',
  language: 'en',
  questionKeys: ['s#q1', 's#q2', 's#q3'],
  answers: [0, 2, -1],
  correct: 1,
  wrong: 1,
  skipped: 1,
  score: 0.75,
  maxScore: 3,
  sections: [{ name: 'GS', correct: 1, wrong: 1, skipped: 1, score: 0.75 }],
  durationSeconds: 180,
  timeTakenSeconds: 120,
  autoSubmitted: false,
  startedAt: Timestamp.fromMillis(Date.now() - 120000),
  finishedAt: serverTimestamp(),
  ...over,
});

describe('mockAttempts', () => {
  test('owner creates a valid attempt and reads it; nobody else', async () => {
    await assertSucceeds(setDoc(doc(alice(), 'users/alice/mockAttempts/a1'), attempt()));
    await assertSucceeds(getDoc(doc(alice(), 'users/alice/mockAttempts/a1')));
    await assertFails(getDoc(doc(bob(), 'users/alice/mockAttempts/a1')));
    await assertFails(setDoc(doc(bob(), 'users/alice/mockAttempts/a2'), attempt()));
  });
  test('sections may carry results per topic', async () => {
    const topics = [{ subjectId: 'maths', topicId: 'ratio', correct: 1, wrong: 1, skipped: 1 }];
    const sections = [{ name: 'Maths', correct: 1, wrong: 1, skipped: 1, score: 1, topics }];
    await assertSucceeds(setDoc(doc(alice(), 'users/alice/mockAttempts/a1'), attempt({ sections })));
  });
  test('append-only', async () => {
    await assertSucceeds(setDoc(doc(alice(), 'users/alice/mockAttempts/a1'), attempt()));
    await assertFails(updateDoc(doc(alice(), 'users/alice/mockAttempts/a1'), { score: 3 }));
    await assertFails(deleteDoc(doc(alice(), 'users/alice/mockAttempts/a1')));
  });
  test('rejects inconsistent counts, score above max, extra fields, client time', async () => {
    const p = (o) => setDoc(doc(alice(), 'users/alice/mockAttempts/x'), attempt(o));
    await assertFails(p({ correct: 2 }));
    await assertFails(p({ questionKeys: ['a'] }));
    await assertFails(p({ score: 4 }));
    await assertFails(p({ rank: 1 }));
    await assertFails(p({ finishedAt: Timestamp.now() }));
    await assertFails(p({ answers: [], questionKeys: [], correct: 0, wrong: 0, skipped: 0 }));
  });
});

describe('seenQuestions', () => {
  const ref = (db) => doc(db, 'users/alice/seenQuestions/e');
  test('owner adds ids with arrayUnion and can reset', async () => {
    await assertSucceeds(setDoc(ref(alice()), { ids: arrayUnion('s#q1'), updatedAt: serverTimestamp() }, { merge: true }));
    await assertSucceeds(setDoc(ref(alice()), { ids: arrayUnion('s#q2'), updatedAt: serverTimestamp() }, { merge: true }));
    const d = await getDoc(ref(alice()));
    if (d.data().ids.length !== 2) throw new Error('ids not merged');
    await assertSucceeds(deleteDoc(ref(alice())));
  });
  test('others and odd fields refused', async () => {
    await assertFails(getDoc(ref(bob())));
    await assertFails(setDoc(ref(bob()), { ids: [], updatedAt: serverTimestamp() }));
    await assertFails(setDoc(ref(alice()), { ids: [], updatedAt: serverTimestamp(), x: 1 }));
    await assertFails(setDoc(ref(alice()), { ids: 'a', updatedAt: serverTimestamp() }));
  });
});
