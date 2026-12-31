// Rules tests: previous papers (pyq), later: exam calendar, doubts, weak topics.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import { assertFails, assertSucceeds, initializeTestEnvironment } from '@firebase/rules-unit-testing';
import { deleteDoc, doc, getDoc, serverTimestamp, setDoc, Timestamp, updateDoc, writeBatch } from 'firebase/firestore';

let env;
before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-exam-app-extras',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});
after(() => env.cleanup());
beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, 'pyq/e'), { examId: 'e', published: true, papers: [] });
    await setDoc(doc(db, 'examCalendar/e'), { examId: 'e', published: true, events: [] });
    await setDoc(doc(db, 'users/alice'), { displayName: 'A', createdAt: Timestamp.fromMillis(1), updatedAt: Timestamp.fromMillis(1) });
    await setDoc(doc(db, 'pyq/draft'), { examId: 'draft', published: false, papers: [] });
  });
});

const alice = () => env.authenticatedContext('alice').firestore();
const admin = () => env.authenticatedContext('admin', { admin: true }).firestore();
const anon = () => env.unauthenticatedContext().firestore();

describe('pyq', () => {
  test('signed-in users read published only', async () => {
    await assertSucceeds(getDoc(doc(alice(), 'pyq/e')));
    await assertFails(getDoc(doc(alice(), 'pyq/draft')));
    await assertFails(getDoc(doc(anon(), 'pyq/e')));
    await assertSucceeds(getDoc(doc(admin(), 'pyq/draft')));
  });
  test('only admins write', async () => {
    await assertFails(setDoc(doc(alice(), 'pyq/e'), { published: true, papers: [] }));
    await assertSucceeds(setDoc(doc(admin(), 'pyq/x'), { published: true }));
  });
});

describe('gk', () => {
  for (const c of ['gkDaily', 'gkLibrary']) {
    test(`${c}: signed-in users read published only; admin writes`, async () => {
      await assertSucceeds(setDoc(doc(admin(), `${c}/a`), { published: true, date: '2026-12-31' }));
      await assertSucceeds(setDoc(doc(admin(), `${c}/b`), { published: false, date: '2026-12-30' }));
      await assertSucceeds(getDoc(doc(alice(), `${c}/a`)));
      await assertFails(getDoc(doc(alice(), `${c}/b`)));
      await assertFails(getDoc(doc(anon(), `${c}/a`)));
      await assertFails(setDoc(doc(alice(), `${c}/a`), { published: true }));
    });
  }
});

describe('examCalendar', () => {
  test('signed-in read; admin-only write', async () => {
    await assertSucceeds(getDoc(doc(alice(), 'examCalendar/e')));
    await assertFails(getDoc(doc(anon(), 'examCalendar/e')));
    await assertFails(setDoc(doc(alice(), 'examCalendar/e'), { published: true, events: [] }));
    await assertSucceeds(setDoc(doc(admin(), 'examCalendar/e'), { published: true, events: [] }));
  });
});

describe('doubts + weak topics', () => {
  const d = (over = {}) => ({ text: 'What is GDP?', examId: 'e', topic: 'Economy', status: 'open', createdAt: serverTimestamp(), ...over });
  const ask = (db, id, data = d()) => {
    const b = writeBatch(db);
    b.set(doc(db, `users/alice/doubts/${id}`), data);
    b.update(doc(db, 'users/alice'), { lastDoubtAt: serverTimestamp(), updatedAt: serverTimestamp() });
    return b.commit();
  };
  test('one doubt per minute; lastDoubtAt cannot be set to the past', async () => {
    await assertFails(setDoc(doc(alice(), 'users/alice/doubts/x'), d()));
    await assertSucceeds(ask(alice(), 'a1'));
    await assertFails(ask(alice(), 'a2'));
    await assertFails(updateDoc(doc(alice(), 'users/alice'), { lastDoubtAt: Timestamp.fromMillis(1), updatedAt: serverTimestamp() }));
  });
  test('owner asks, reads, deletes; cannot answer', async () => {
    await assertSucceeds(ask(alice(), 'd1'));
    await assertSucceeds(getDoc(doc(alice(), 'users/alice/doubts/d1')));
    await assertFails(updateDoc(doc(alice(), 'users/alice/doubts/d1'), { status: 'answered', answer: 'x' }));
    await assertSucceeds(deleteDoc(doc(alice(), 'users/alice/doubts/d1')));
  });
  test('rejects other users, answered status, extra fields, bad length', async () => {
    await assertFails(setDoc(doc(alice(), 'users/bob/doubts/d1'), d()));
    await assertFails(getDoc(doc(env.authenticatedContext('bob').firestore(), 'users/alice/doubts/x')));
    await assertFails(ask(alice(), 'd2', d({ status: 'answered' })));
    await assertFails(ask(alice(), 'd3', d({ answer: 'self' })));
    await assertFails(ask(alice(), 'd4', d({ text: 'hi' })));
    await assertFails(ask(alice(), 'd5', d({ text: 'x'.repeat(1001) })));
  });
  test('topic progress accepts markedWeak bool only', async () => {
    const p = (w) => ({ examId: 'e', subjectId: 's', topicId: 't', markedWeak: w, updatedAt: serverTimestamp() });
    await assertSucceeds(setDoc(doc(alice(), 'users/alice/topicProgress/e--s--t'), p(true)));
    await assertFails(setDoc(doc(alice(), 'users/alice/topicProgress/e--s--t'), p('yes')));
  });
});

describe('deletionRequests', () => {
  test('owner requests once with server time only', async () => {
    await assertFails(setDoc(doc(alice(), 'deletionRequests/bob'), { requestedAt: serverTimestamp() }));
    await assertFails(setDoc(doc(alice(), 'deletionRequests/alice'), { requestedAt: serverTimestamp(), why: 'x' }));
    await assertSucceeds(setDoc(doc(alice(), 'deletionRequests/alice'), { requestedAt: serverTimestamp() }));
    await assertSucceeds(getDoc(doc(alice(), 'deletionRequests/alice')));
    await assertFails(deleteDoc(doc(alice(), 'deletionRequests/alice')));
  });
});
