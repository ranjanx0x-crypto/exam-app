// Firestore over REST using the Firebase CLI's own login on this PC
// (`firebase login`). No service-account key. Owner credentials bypass
// security rules, like the Admin SDK. Same interface as FirestoreStore.
import { execSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { join } from 'node:path';

// ---- value encoding -------------------------------------------------------
export function encode(v) {
  if (v === null || v === undefined) return { nullValue: null };
  if (typeof v === 'boolean') return { booleanValue: v };
  if (typeof v === 'number') return Number.isInteger(v) ? { integerValue: String(v) } : { doubleValue: v };
  if (typeof v === 'string') return { stringValue: v };
  if (v instanceof Date) return { timestampValue: v.toISOString() };
  if (Array.isArray(v)) return { arrayValue: { values: v.map(encode) } };
  if (typeof v === 'object') return { mapValue: { fields: encodeFields(v) } };
  throw new Error(`cannot encode ${typeof v}`);
}

export function encodeFields(obj) {
  return Object.fromEntries(Object.entries(obj).filter(([, x]) => x !== undefined).map(([k, x]) => [k, encode(x)]));
}

export function decode(v) {
  if ('nullValue' in v) return null;
  if ('booleanValue' in v) return v.booleanValue;
  if ('integerValue' in v) return Number(v.integerValue);
  if ('doubleValue' in v) return v.doubleValue;
  if ('stringValue' in v) return v.stringValue;
  if ('timestampValue' in v) return v.timestampValue;
  if ('arrayValue' in v) return (v.arrayValue.values ?? []).map(decode);
  if ('mapValue' in v) return decodeFields(v.mapValue.fields ?? {});
  if ('referenceValue' in v) return v.referenceValue;
  throw new Error(`cannot decode ${Object.keys(v)}`);
}

export function decodeFields(fields) {
  return Object.fromEntries(Object.entries(fields).map(([k, x]) => [k, decode(x)]));
}

const nowTransform = (field = 'updatedAt') => ({ fieldPath: field, setToServerValue: 'REQUEST_TIME' });

/** Every per-user subcollection (keep in sync with firestore.rules). */
export const USER_SUBCOLLECTIONS = ['attempts', 'topicProgress', 'mockAttempts', 'seenQuestions', 'doubts'];

// ---- store ----------------------------------------------------------------
export class RestStore {
  /**
   * @param {{ projectId: string, fetchImpl?: typeof fetch, tokenProvider?: () => string }} opts
   */
  constructor({ projectId, fetchImpl = fetch, tokenProvider = cliAccessToken }) {
    this.projectId = projectId;
    this.fetch = fetchImpl;
    this.token = tokenProvider;
    this.root = `projects/${projectId}/databases/(default)/documents`;
    this.base = `https://firestore.googleapis.com/v1/${this.root}`;
  }

  async #call(method, url, body) {
    const res = await this.fetch(url, {
      method,
      headers: { Authorization: `Bearer ${this.token()}`, 'Content-Type': 'application/json' },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
    const json = res.status === 204 ? {} : await res.json();
    if (!res.ok) throw new Error(`Firestore ${method} ${res.status}: ${json.error?.message ?? JSON.stringify(json)}`);
    return json;
  }

  #name(path) {
    return `${this.root}/${path}`;
  }

  async #list(path, fields) {
    const out = [];
    let pageToken = '';
    const mask = (fields ?? []).map((f) => `&mask.fieldPaths=${f}`).join('');
    do {
      const q = `pageSize=300${mask}${pageToken ? `&pageToken=${encodeURIComponent(pageToken)}` : ''}`;
      const r = await this.#call('GET', `${this.base}/${path}?${q}`);
      for (const d of r.documents ?? []) out.push({ id: d.name.split('/').pop(), ...decodeFields(d.fields ?? {}) });
      pageToken = r.nextPageToken ?? '';
    } while (pageToken);
    return out;
  }

  async #commit(writes, transaction) {
    return this.#call('POST', `${this.base}:commit`, { writes, ...(transaction ? { transaction } : {}) });
  }

  #write(path, data, { mustNotExist = false, mustExist = false, mask } = {}) {
    return {
      update: { name: this.#name(path), fields: encodeFields(data) },
      ...(mask ? { updateMask: { fieldPaths: mask } } : {}),
      updateTransforms: [nowTransform()],
      ...(mustNotExist ? { currentDocument: { exists: false } } : mustExist ? { currentDocument: { exists: true } } : {}),
    };
  }

  listExams() {
    return this.#list('exams');
  }

  async createExam(id, data) {
    await this.#commit([this.#write(`exams/${id}`, data, { mustNotExist: true })]);
  }

  async setExamPublished(id, published) {
    await this.#commit([this.#write(`exams/${id}`, { published }, { mustExist: true, mask: ['published'] })]);
  }

  listSubjects(examId) {
    return this.#list(`exams/${examId}/subjects`);
  }

  async saveSubjects(examId, subjects) {
    await this.#commit(subjects.map(({ id, ...d }) => this.#write(`exams/${examId}/subjects/${id}`, d)));
  }

  async listSetsForTopic(examId, subjectId, topicId) {
    const eq = (field, value) => ({ fieldFilter: { field: { fieldPath: field }, op: 'EQUAL', value: encode(value) } });
    const rows = await this.#call('POST', `${this.base}:runQuery`, {
      structuredQuery: {
        from: [{ collectionId: 'questionSets' }],
        where: { compositeFilter: { op: 'AND', filters: [eq('examId', examId), eq('subjectId', subjectId), eq('topicId', topicId)] } },
      },
    });
    return rows
      .filter((r) => r.document)
      .map((r) => ({ id: r.document.name.split('/').pop(), ...decodeFields(r.document.fields ?? {}) }));
  }

  /** Creates the set and adds its summary to the subject in one transaction. */
  async publishSet({ id, ...set }, summary) {
    const { transaction } = await this.#call('POST', `${this.base}:beginTransaction`, {});
    const subjPath = `exams/${set.examId}/subjects/${set.subjectId}`;
    const subj = await this.#call('GET', `${this.base}/${subjPath}?transaction=${encodeURIComponent(transaction)}`);
    const data = decodeFields(subj.fields ?? {});
    const topics = (data.topics ?? []).map((t) =>
      t.id === set.topicId ? { ...t, sets: [...(t.sets ?? []).filter((s) => s.id !== summary.id), summary] } : t,
    );
    if (!topics.some((t) => t.id === set.topicId)) throw new Error(`topic ${set.topicId} missing`);
    await this.#commit(
      [
        this.#write(`questionSets/${id}`, set, { mustNotExist: true }),
        this.#write(subjPath, { topics }, { mustExist: true, mask: ['topics'] }),
      ],
      transaction,
    );
  }

  /** Page count of a topic's full lesson, kept in the subject so lists can show it. */
  async setLessonPages(examId, subjectId, topicId, pages) {
    const subjPath = `exams/${examId}/subjects/${subjectId}`;
    const { transaction } = await this.#call('POST', `${this.base}:beginTransaction`, {});
    const subj = await this.#call('GET', `${this.base}/${subjPath}?transaction=${encodeURIComponent(transaction)}`);
    const topics = decodeFields(subj.fields ?? {}).topics ?? [];
    const topic = topics.find((t) => t.id === topicId);
    // Still a commit when nothing changes: it ends the transaction.
    if (!topic || (topic.lessonPages ?? 0) === pages) {
      await this.#commit([], transaction);
      return;
    }
    topic.lessonPages = pages;
    await this.#commit([this.#write(subjPath, { topics }, { mustExist: true, mask: ['topics'] })], transaction);
  }

  async listNoteIds() {
    return (await this.#list('notes', ['examId'])).map((d) => d.id);
  }

  /** Creates or replaces the notes doc. */
  async saveNote(id, data) {
    await this.#commit([this.#write(`notes/${id}`, data)]);
  }

  async listGuideIds() {
    return (await this.#list('examGuides', ['examId'])).map((d) => d.id);
  }

  /** Creates or replaces the exam guide. */
  async saveGuide(id, data) {
    await this.#commit([this.#write(`examGuides/${id}`, data)]);
  }

  listDeletionRequests() {
    return this.#list('deletionRequests');
  }

  /**
   * Deletes everything stored for one user (Firestore + Firebase Auth
   * account), then the request itself. Play policy: account deletion.
   */
  async deleteUser(uid) {
    const paths = [];
    for (const sub of USER_SUBCOLLECTIONS) {
      for (const d of await this.#list(`users/${uid}/${sub}`, ['__name__'])) paths.push(`users/${uid}/${sub}/${d.id}`);
    }
    paths.push(`users/${uid}`, `consents/${uid}`, `entitlements/${uid}`);
    for (let i = 0; i < paths.length; i += 400) {
      await this.#commit(paths.slice(i, i + 400).map((p) => ({ delete: this.#name(p) })));
    }
    const res = await this.fetch(`https://identitytoolkit.googleapis.com/v1/projects/${this.projectId}/accounts:delete`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${this.token()}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ localId: uid }),
    });
    if (!res.ok && res.status !== 400) throw new Error(`Auth delete ${res.status}: ${await res.text()}`);
    await this.#commit([{ delete: this.#name(`deletionRequests/${uid}`) }]);
    return paths.length;
  }

  /** Unanswered doubts of all students (collection group, no index needed). */
  async listOpenDoubts(limit = 20) {
    const rows = await this.#call('POST', `${this.base}:runQuery`, {
      structuredQuery: { from: [{ collectionId: 'doubts', allDescendants: true }], limit: 500 },
    });
    return rows
      .filter((r) => r.document)
      .map((r) => ({ path: r.document.name.slice(this.root.length + 1), ...decodeFields(r.document.fields ?? {}) }))
      .filter((d) => d.status === 'open')
      .slice(0, limit)
      .map(({ path, text, examId, topic }) => ({ path, text, examId, topic }));
  }

  async answerDoubt(path, data) {
    const w = this.#write(path, { status: 'answered', ...data }, { mustExist: true, mask: ['status', ...Object.keys(data)] });
    w.updateTransforms = [nowTransform('answeredAt')];
    await this.#commit([w]);
  }

  /** One document's fields, or null if it does not exist. */
  async getDoc(collection, id) {
    try {
      const d = await this.#call('GET', `${this.base}/${collection}/${encodeURIComponent(id)}`);
      return decodeFields(d.fields ?? {});
    } catch (e) {
      if (/ 404:/.test(e.message)) return null;
      throw e;
    }
  }

  /**
   * Push notification via FCM HTTP v1 (free on Spark), with the same CLI
   * login (cloud-platform scope). `message` is an FCM v1 Message object.
   */
  async sendPush(message) {
    const res = await this.fetch(`https://fcm.googleapis.com/v1/projects/${this.projectId}/messages:send`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${this.token()}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ message }),
    });
    const json = await res.json();
    if (!res.ok) throw new Error(`FCM ${res.status}: ${json.error?.message ?? JSON.stringify(json)}`);
    return json.name;
  }

  /** Creates or replaces any document (pyq, examCalendar...). */
  async saveDoc(collection, id, data) {
    await this.#commit([this.#write(`${collection}/${id}`, data)]);
  }

  async logRun(runId, data) {
    await this.#commit([
      {
        update: { name: this.#name(`aiRuns/${runId}`), fields: encodeFields(data) },
        updateTransforms: [nowTransform('finishedAt')],
      },
    ]);
  }
}

// ---- credentials ------------------------------------------------------------
const configPath = () => join(homedir(), '.config', 'configstore', 'firebase-tools.json');

let lastRefresh = 0;
/** Access token from the Firebase CLI login; refreshes it when near expiry. */
export function cliAccessToken() {
  const read = () => JSON.parse(readFileSync(configPath(), 'utf8')).tokens ?? {};
  let t = read();
  if (!t.access_token || (t.expires_at ?? 0) < Date.now() + 120_000) {
    if (Date.now() - lastRefresh < 60_000) throw new Error('Firebase CLI token unavailable. Run `firebase login`.');
    // Any authenticated CLI command refreshes the stored token.
    execSync('firebase projects:list', { stdio: 'ignore', shell: true });
    lastRefresh = Date.now();
    t = read();
  }
  if (!t.access_token) throw new Error('Not logged in to the Firebase CLI. Run `firebase login`.');
  return t.access_token;
}

export function defaultProjectId(firebasercPath) {
  return JSON.parse(readFileSync(firebasercPath, 'utf8').replace(/^﻿/, '')).projects.default;
}
