// Rules tests: notes, study goals on users/{uid}, users/{uid}/topicProgress.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, serverTimestamp, setDoc, Timestamp, updateDoc } from 'firebase/firestore';

let env;
before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-exam-app-study',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});
after(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'notes/e--s--t'), { examId: 'e', published: true, body: { en: 'x' } });
    await setDoc(doc(db, 'notes/e--s--draft'), { examId: 'e', published: false });
    await setDoc(doc(db, 'users/alice'), {
      displayName: 'Asha',
      language: 'or',
      createdAt: Timestamp.fromMillis(1),
      updatedAt: Timestamp.fromMillis(1),
    });
  });
});

const alice = () => env.authenticatedContext('alice').firestore();
const admin = () => env.authenticatedContext('admin', { admin: true }).firestore();
const anon = () => env.unauthenticatedContext().firestore();

describe('notes', () => {
  test('signed-in users read published notes only', async () => {
    await assertSucceeds(getDoc(doc(alice(), 'notes/e--s--t')));
    await assertFails(getDoc(doc(alice(), 'notes/e--s--draft')));
    await assertFails(getDoc(doc(anon(), 'notes/e--s--t')));
    await assertSucceeds(getDoc(doc(admin(), 'notes/e--s--draft')));
  });
  test('only admins write notes', async () => {
    await assertFails(setDoc(doc(alice(), 'notes/e--s--x'), { published: true }));
    await assertSucceeds(setDoc(doc(admin(), 'notes/e--s--x'), { published: true }));
  });
});

describe('users/{uid} study goals', () => {
  const upd = (data) => updateDoc(doc(alice(), 'users/alice'), { ...data, updatedAt: serverTimestamp() });
  test('owner saves goal exams and daily minutes', async () => {
    await assertSucceeds(upd({ goalExams: ['ossc-cgl', 'cbse-10'], dailyMinutes: 60 }));
  });
  test('rejects empty/oversized goals and odd minutes', async () => {
    await assertFails(upd({ goalExams: [] }));
    await assertFails(upd({ goalExams: Array.from({ length: 11 }, (_, i) => `e${i}`) }));
    await assertFails(upd({ goalExams: 'ossc-cgl' }));
    await assertFails(upd({ dailyMinutes: 45 }));
  });
  test('streak fields validated', async () => {
    await assertSucceeds(upd({ streakDays: 3, lastStudyDate: '2026-12-14' }));
    await assertFails(upd({ streakDays: -1 }));
    await assertFails(upd({ lastStudyDate: 'yesterday' }));
  });
  test('other users cannot set goals', async () => {
    const bob = env.authenticatedContext('bob').firestore();
    await assertFails(updateDoc(doc(bob, 'users/alice'), { goalExams: ['x'], updatedAt: serverTimestamp() }));
  });
});

describe('users/{uid}/topicProgress', () => {
  const p = (extra = {}) => ({
    examId: 'e',
    subjectId: 's',
    topicId: 't',
    notesRead: true,
    updatedAt: serverTimestamp(),
    ...extra,
  });
  const ref = (db, id = 'e--s--t', uid = 'alice') => doc(db, `users/${uid}/topicProgress/${id}`);

  test('owner writes, reads and updates own progress', async () => {
    await assertSucceeds(setDoc(ref(alice()), p()));
    await assertSucceeds(setDoc(ref(alice()), p({ bestPct: 80, completedOn: '2026-12-14' }), { merge: true }));
    await assertSucceeds(getDoc(ref(alice())));
    await assertFails(deleteDoc(ref(alice())));
  });
  test('id must match the topic and fields are validated', async () => {
    await assertFails(setDoc(ref(alice(), 'other'), p()));
    await assertFails(setDoc(ref(alice()), p({ bestPct: 101 })));
    await assertFails(setDoc(ref(alice()), p({ completedOn: 'today' })));
    await assertFails(setDoc(ref(alice()), p({ extra: 1 })));
    await assertFails(setDoc(ref(alice()), p({ updatedAt: Timestamp.fromMillis(1) })));
  });
  test('nobody else reads or writes it', async () => {
    const bob = env.authenticatedContext('bob').firestore();
    await assertFails(setDoc(ref(bob), p()));
    await assertFails(getDoc(ref(bob)));
  });
});
