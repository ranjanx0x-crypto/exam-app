// Firestore rules tests for users/{uid}. Run: npm run test:emu (needs Java 21+).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, test } from 'node:test';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  doc,
  deleteDoc,
  getDoc,
  serverTimestamp,
  setDoc,
  updateDoc,
  Timestamp,
} from 'firebase/firestore';

let env;

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-exam-app',
    firestore: { rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8') },
  });
});
after(() => env.cleanup());
beforeEach(() => env.clearFirestore());

const profile = (extra = {}) => ({
  displayName: 'Asha',
  email: 'asha@example.com',
  photoUrl: '',
  language: 'en',
  createdAt: serverTimestamp(),
  updatedAt: serverTimestamp(),
  ...extra,
});

const alice = () => env.authenticatedContext('alice').firestore();
const bob = () => env.authenticatedContext('bob').firestore();
const anon = () => env.unauthenticatedContext().firestore();

async function seedAlice() {
  await env.withSecurityRulesDisabled(async (ctx) => {
    await setDoc(doc(ctx.firestore(), 'users/alice'), {
      displayName: 'Asha',
      email: 'asha@example.com',
      photoUrl: '',
      language: 'en',
      createdAt: Timestamp.fromMillis(1),
      updatedAt: Timestamp.fromMillis(1),
    });
  });
}

describe('users/{uid} create', () => {
  test('owner can create a valid profile', async () => {
    await assertSucceeds(setDoc(doc(alice(), 'users/alice'), profile()));
  });
  test('cannot create someone else\'s profile', async () => {
    await assertFails(setDoc(doc(bob(), 'users/alice'), profile()));
  });
  test('signed-out user cannot create', async () => {
    await assertFails(setDoc(doc(anon(), 'users/alice'), profile()));
  });
  test('cannot add a role field', async () => {
    await assertFails(setDoc(doc(alice(), 'users/alice'), profile({ admin: true })));
  });
  test('cannot back-date createdAt', async () => {
    await assertFails(
      setDoc(doc(alice(), 'users/alice'), profile({ createdAt: Timestamp.fromMillis(1) })),
    );
  });
  test('rejects over-long display name', async () => {
    await assertFails(
      setDoc(doc(alice(), 'users/alice'), profile({ displayName: 'x'.repeat(101) })),
    );
  });
  test('rejects invalid language code', async () => {
    await assertFails(setDoc(doc(alice(), 'users/alice'), profile({ language: 'EN-us' })));
  });
});

describe('users/{uid} read, update, delete', () => {
  test('owner can read own profile', async () => {
    await seedAlice();
    await assertSucceeds(getDoc(doc(alice(), 'users/alice')));
  });
  test('others cannot read it', async () => {
    await seedAlice();
    await assertFails(getDoc(doc(bob(), 'users/alice')));
    await assertFails(getDoc(doc(anon(), 'users/alice')));
  });
  test('owner can update allowed fields', async () => {
    await seedAlice();
    await assertSucceeds(
      updateDoc(doc(alice(), 'users/alice'), { displayName: 'A', updatedAt: serverTimestamp() }),
    );
  });
  test('owner cannot change createdAt', async () => {
    await seedAlice();
    await assertFails(
      updateDoc(doc(alice(), 'users/alice'), {
        createdAt: serverTimestamp(),
        updatedAt: serverTimestamp(),
      }),
    );
  });
  test('update must refresh updatedAt', async () => {
    await seedAlice();
    await assertFails(updateDoc(doc(alice(), 'users/alice'), { displayName: 'A' }));
  });
  test('owner cannot add a premium flag', async () => {
    await seedAlice();
    await assertFails(
      updateDoc(doc(alice(), 'users/alice'), { premium: true, updatedAt: serverTimestamp() }),
    );
  });
  test('client delete is blocked', async () => {
    await seedAlice();
    await assertFails(deleteDoc(doc(alice(), 'users/alice')));
  });
});

describe('everything else stays locked', () => {
  test('signed-in user cannot read or write other collections', async () => {
    await assertFails(getDoc(doc(alice(), 'entitlements/bob')));
    await assertFails(setDoc(doc(alice(), 'entitlements/alice'), { plan: 'premium' }));
    await assertFails(setDoc(doc(alice(), 'auditLog/x'), { a: 1 }));
    await assertFails(getDoc(doc(alice(), 'mockKeys/m1')));
  });
});
