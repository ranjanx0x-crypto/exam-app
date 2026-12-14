#!/usr/bin/env node
// Grant or remove the `admin` custom claim on a Firebase Auth user.
//
//   node tools/set-admin.mjs <uid> [--remove] [--project <id>]
//
// Uses the Firebase CLI's own login (run `firebase login` once; any firebase
// command refreshes the token). No service-account keys are needed or stored.
// The user must sign out and in again, or press Refresh in the admin app.
import { readFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';

const args = process.argv.slice(2);
let uid;
let project;
let remove = false;
for (let i = 0; i < args.length; i++) {
  if (args[i] === '--remove') remove = true;
  else if (args[i] === '--project') project = args[++i];
  else if (!uid) uid = args[i];
}
project ??= JSON.parse(
  readFileSync(new URL('../.firebaserc', import.meta.url), 'utf8').replace(/^﻿/, ''),
).projects.default;

if (!uid) {
  console.error('Usage: node tools/set-admin.mjs <uid> [--remove] [--project <id>]');
  process.exit(2);
}

const store = JSON.parse(readFileSync(join(homedir(), '.config', 'configstore', 'firebase-tools.json'), 'utf8'));
const token = store.tokens?.access_token;
if (!token || (store.tokens.expires_at && store.tokens.expires_at < Date.now() + 60_000)) {
  console.error('Firebase CLI token missing or expired. Run `firebase projects:list` (or `firebase login`) and retry.');
  process.exit(1);
}

const base = `https://identitytoolkit.googleapis.com/v1/projects/${project}`;
const headers = {
  Authorization: `Bearer ${token}`,
  'Content-Type': 'application/json',
  'x-goog-user-project': project,
};

async function call(path, body) {
  const res = await fetch(`${base}/${path}`, { method: 'POST', headers, body: JSON.stringify(body) });
  const json = await res.json();
  if (!res.ok) throw new Error(`${path}: ${res.status} ${JSON.stringify(json.error ?? json)}`);
  return json;
}

const found = await call('accounts:lookup', { localId: [uid] });
const user = found.users?.[0];
if (!user) {
  console.error(`No user with uid ${uid} in ${project}. They must sign in once first.`);
  process.exit(1);
}
const claims = user.customAttributes ? JSON.parse(user.customAttributes) : {};
if (remove) delete claims.admin;
else claims.admin = true;

await call('accounts:update', { localId: uid, customAttributes: JSON.stringify(claims) });
const after = (await call('accounts:lookup', { localId: [uid] })).users[0];
console.log(`Project ${project}: uid ${uid} claims now ${after.customAttributes ?? '{}'}`);
