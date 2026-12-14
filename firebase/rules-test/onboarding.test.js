// Rules tests: birth date / age group, parental consent, admin draft reads.
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  doc,
  getDoc,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
  writeBatch,
} from 'firebase/firestore';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-exam-app-onboarding',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});
after(() => env.cleanup());

const base = {
  displayName: 'Asha', email: 'a@example.com', photoUrl: '', language: 'or',
  createdAt: Timestamp.fromMillis(1), updatedAt: Timestamp.fromMillis(1),
};

async function seed(uid, extra = {}) {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), `users/${uid}`), { ...base, ...extra });
  });
}

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'exams/draft'), { name: 'D', published: false, order: 1 });
    await setDoc(doc(ctx.firestore(), 'questionSets/draft'), { published: false, premium: false });
  });
});

const db = (uid, claims) => env.authenticatedContext(uid, claims).firestore();
const y = new Date().getUTCFullYear();
const age = (n) => `${y - n}-01-01`;

const setBirth = (uid, birthDate, ageGroup) =>
  updateDoc(doc(db(uid), `users/${uid}`), { birthDate, ageGroup, updatedAt: serverTimestamp() });

describe('birth date and age group', () => {
  test('adult sets birth date once', async () => {
    await seed('u');
    await assertSucceeds(setBirth('u', age(30), 'adult'));
    await assertFails(setBirth('u', age(10), 'minor'));
  });
  test('minor sets minor group', async () => {
    await seed('u');
    await assertSucceeds(setBirth('u', age(15), 'minor'));
  });
  test('age group must match birth date', async () => {
    await seed('u');
    await assertFails(setBirth('u', age(15), 'adult'));
    await assertFails(setBirth('u', age(30), 'minor'));
  });
  test('rejects bad values', async () => {
    await seed('u');
    await assertFails(setBirth('u', `${y + 1}-01-01`, 'minor'));
    await assertFails(setBirth('u', '2000-13-01', 'adult'));
    await assertFails(setBirth('u', 'yesterday', 'adult'));
    await assertFails(setBirth('u', age(30), 'teen'));
  });
  test('both fields together', async () => {
    await seed('u');
    await assertFails(updateDoc(doc(db('u'), 'users/u'), { birthDate: age(30), updatedAt: serverTimestamp() }));
  });
  test('others cannot set it', async () => {
    await seed('u');
    await assertFails(updateDoc(doc(db('v'), 'users/u'), { birthDate: age(30), ageGroup: 'adult', updatedAt: serverTimestamp() }));
  });
});

const consent = (extra = {}) => ({
  parentName: 'Ravi', relationship: 'parent', parentEmail: 'ravi@example.com',
  method: 'self_declared', status: 'pending_verification', declaredAt: serverTimestamp(),
  ...extra,
});

function consentBatch(uid, data = consent(), profile = { parentConsent: 'pending_verification' }) {
  const d = db(uid);
  const b = writeBatch(d);
  b.set(doc(d, `consents/${uid}`), data);
  b.update(doc(d, `users/${uid}`), { ...profile, updatedAt: serverTimestamp() });
  return b.commit();
}

describe('parental consent', () => {
  test('minor records a pending consent with profile flag', async () => {
    await seed('kid', { birthDate: age(15), ageGroup: 'minor' });
    await assertSucceeds(consentBatch('kid'));
    await assertSucceeds(getDoc(doc(db('kid'), 'consents/kid')));
  });
  test('client cannot mark consent verified', async () => {
    await seed('kid', { birthDate: age(15), ageGroup: 'minor' });
    await assertFails(consentBatch('kid', consent({ status: 'verified' })));
    await assertFails(consentBatch('kid', consent(), { parentConsent: 'verified' }));
  });
  test('profile flag needs the consent document', async () => {
    await seed('kid', { birthDate: age(15), ageGroup: 'minor' });
    await assertFails(updateDoc(doc(db('kid'), 'users/kid'), { parentConsent: 'pending_verification', updatedAt: serverTimestamp() }));
  });
  test('adults cannot create consent records', async () => {
    await seed('adult', { birthDate: age(30), ageGroup: 'adult' });
    await assertFails(consentBatch('adult'));
  });
  test('invalid email or relationship rejected; no edits later', async () => {
    await seed('kid', { birthDate: age(15), ageGroup: 'minor' });
    await assertFails(consentBatch('kid', consent({ parentEmail: 'nope' })));
    await assertFails(consentBatch('kid', consent({ relationship: 'friend' })));
    await assertSucceeds(consentBatch('kid'));
    await assertFails(updateDoc(doc(db('kid'), 'consents/kid'), { parentEmail: 'x@y.com' }));
  });
  test('nobody else reads it', async () => {
    await seed('kid', { birthDate: age(15), ageGroup: 'minor' });
    await assertSucceeds(consentBatch('kid'));
    await assertFails(getDoc(doc(db('other'), 'consents/kid')));
  });
});

describe('admin drafts', () => {
  test('admin reads unpublished content; students do not', async () => {
    await assertSucceeds(getDoc(doc(db('a', { admin: true }), 'exams/draft')));
    await assertSucceeds(getDoc(doc(db('a', { admin: true }), 'questionSets/draft')));
    await assertFails(getDoc(doc(db('s'), 'exams/draft')));
  });
});
