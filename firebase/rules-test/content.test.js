// Rules tests: exams, subjects, questionSets, entitlements, attempts.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  addDoc,
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  orderBy,
  query,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
  where,
} from 'firebase/firestore';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-exam-app-content',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});
after(() => env.cleanup());

const day = 24 * 3600 * 1000;

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'exams/pub'), { name: { en: 'Pub' }, published: true, order: 1 });
    await setDoc(doc(db, 'exams/draft'), { name: { en: 'Draft' }, published: false, order: 2 });
    await setDoc(doc(db, 'exams/pub/subjects/s1'), { name: 'S1', order: 1, topics: [] });
    await setDoc(doc(db, 'exams/draft/subjects/s1'), { name: 'S1', order: 1, topics: [] });
    const set = { examId: 'pub', subjectId: 's1', topicId: 't1', title: 'Set', language: 'en', version: 1, questions: [] };
    await setDoc(doc(db, 'questionSets/free'), { ...set, published: true, premium: false });
    await setDoc(doc(db, 'questionSets/paid'), { ...set, published: true, premium: true });
    await setDoc(doc(db, 'questionSets/unpub'), { ...set, published: false, premium: false });
    await setDoc(doc(db, 'entitlements/payer'), { plan: 'premium', expiresAt: Timestamp.fromMillis(Date.now() + day) });
    await setDoc(doc(db, 'entitlements/lapsed'), { plan: 'premium', expiresAt: Timestamp.fromMillis(Date.now() - day) });
  });
});

const as = (uid, claims) => env.authenticatedContext(uid, claims).firestore();
const anon = () => env.unauthenticatedContext().firestore();

describe('exams and subjects', () => {
  test('signed-in user lists published exams', async () => {
    const q = query(collection(as('u'), 'exams'), where('published', '==', true), orderBy('order'));
    await assertSucceeds(getDocs(q));
  });
  test('unfiltered exam list is denied (would expose drafts)', async () => {
    await assertFails(getDocs(collection(as('u'), 'exams')));
  });
  test('draft exam and its subjects are hidden', async () => {
    await assertFails(getDoc(doc(as('u'), 'exams/draft')));
    await assertFails(getDocs(collection(as('u'), 'exams/draft/subjects')));
  });
  test('published exam subjects readable', async () => {
    await assertSucceeds(getDocs(collection(as('u'), 'exams/pub/subjects')));
  });
  test('signed-out user reads nothing', async () => {
    await assertFails(getDoc(doc(anon(), 'exams/pub')));
  });
  test('only admins write content', async () => {
    await assertFails(setDoc(doc(as('u'), 'exams/x'), { name: 'X', published: true, order: 0 }));
    await assertSucceeds(setDoc(doc(as('a', { admin: true }), 'exams/x'), { name: 'X', published: true, order: 0 }));
    await assertFails(setDoc(doc(as('u'), 'questionSets/x'), { published: true }));
  });
});

describe('questionSets', () => {
  test('free published set readable', async () => {
    await assertSucceeds(getDoc(doc(as('u'), 'questionSets/free')));
  });
  test('unpublished set hidden', async () => {
    await assertFails(getDoc(doc(as('u'), 'questionSets/unpub')));
  });
  test('premium set needs an active entitlement', async () => {
    await assertFails(getDoc(doc(as('u'), 'questionSets/paid')));
    await assertFails(getDoc(doc(as('lapsed'), 'questionSets/paid')));
    await assertSucceeds(getDoc(doc(as('payer'), 'questionSets/paid')));
  });
});

describe('entitlements', () => {
  test('owner reads own, nobody writes from client', async () => {
    await assertSucceeds(getDoc(doc(as('payer'), 'entitlements/payer')));
    await assertFails(getDoc(doc(as('u'), 'entitlements/payer')));
    await assertFails(setDoc(doc(as('u'), 'entitlements/u'), { plan: 'premium', expiresAt: Timestamp.fromMillis(Date.now() + day) }));
    await assertFails(updateDoc(doc(as('payer'), 'entitlements/payer'), { expiresAt: Timestamp.fromMillis(Date.now() + 99 * day) }));
  });
});

const attempt = (extra = {}) => ({
  setId: 'free', setVersion: 1, examId: 'pub', subjectId: 's1', topicId: 't1',
  title: 'Set', answers: [0, 2, -1], correct: 1, wrong: 1, skipped: 1,
  startedAt: Timestamp.fromMillis(Date.now() - 60000),
  finishedAt: serverTimestamp(),
  ...extra,
});

describe('users/{uid}/attempts', () => {
  test('owner saves a consistent attempt', async () => {
    await assertSucceeds(addDoc(collection(as('u'), 'users/u/attempts'), attempt()));
  });
  test('cannot write into another user history', async () => {
    await assertFails(addDoc(collection(as('v'), 'users/u/attempts'), attempt()));
  });
  test('counts must add up to answers', async () => {
    await assertFails(addDoc(collection(as('u'), 'users/u/attempts'), attempt({ correct: 3 })));
  });
  test('no extra fields', async () => {
    await assertFails(addDoc(collection(as('u'), 'users/u/attempts'), attempt({ rank: 1 })));
  });
  test('finishedAt must be server time; startedAt not in future', async () => {
    await assertFails(addDoc(collection(as('u'), 'users/u/attempts'), attempt({ finishedAt: Timestamp.fromMillis(1) })));
    await assertFails(addDoc(collection(as('u'), 'users/u/attempts'), attempt({ startedAt: Timestamp.fromMillis(Date.now() + day) })));
  });
  test('history is append-only and private', async () => {
    const ref = doc(as('u'), 'users/u/attempts/a1');
    await assertSucceeds(setDoc(ref, attempt()));
    await assertFails(updateDoc(ref, { correct: 2 }));
    await assertFails(deleteDoc(ref));
    await assertSucceeds(getDoc(ref));
    await assertFails(getDoc(doc(as('v'), 'users/u/attempts/a1')));
  });
});
