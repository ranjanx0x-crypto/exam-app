// Firestore access via the Admin SDK (bypasses security rules; runs only in
// the GitHub Actions job with the owner's service account).
import { cert, initializeApp } from 'firebase-admin/app';
import { FieldValue, getFirestore } from 'firebase-admin/firestore';

export class FirestoreStore {
  constructor(serviceAccountJson) {
    const sa = JSON.parse(serviceAccountJson);
    initializeApp({ credential: cert(sa), projectId: sa.project_id });
    this.db = getFirestore();
    this.projectId = sa.project_id;
  }

  async listExams() {
    const s = await this.db.collection('exams').get();
    return s.docs.map((d) => ({ id: d.id, ...d.data() }));
  }

  async createExam(id, data) {
    await this.db.collection('exams').doc(id).create({ ...data, updatedAt: FieldValue.serverTimestamp() });
  }

  async setExamPublished(id, published) {
    await this.db.collection('exams').doc(id).update({ published, updatedAt: FieldValue.serverTimestamp() });
  }

  async listSubjects(examId) {
    const s = await this.db.collection('exams').doc(examId).collection('subjects').get();
    return s.docs.map((d) => ({ id: d.id, ...d.data() }));
  }

  async saveSubjects(examId, subjects) {
    const batch = this.db.batch();
    for (const { id, ...data } of subjects) {
      batch.set(this.db.collection('exams').doc(examId).collection('subjects').doc(id), {
        ...data,
        updatedAt: FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  async listSetsForTopic(examId, subjectId, topicId) {
    const s = await this.db
      .collection('questionSets')
      .where('examId', '==', examId)
      .where('subjectId', '==', subjectId)
      .where('topicId', '==', topicId)
      .get();
    return s.docs.map((d) => ({ id: d.id, ...d.data() }));
  }

  /** Writes the set and its summary in the subject atomically. */
  async publishSet(set, summary) {
    const subjectRef = this.db.collection('exams').doc(set.examId).collection('subjects').doc(set.subjectId);
    await this.db.runTransaction(async (tx) => {
      const subj = await tx.get(subjectRef);
      if (!subj.exists) throw new Error(`subject ${set.subjectId} missing`);
      const topics = (subj.data().topics ?? []).map((t) =>
        t.id === set.topicId ? { ...t, sets: [...(t.sets ?? []).filter((s) => s.id !== summary.id), summary] } : t,
      );
      tx.create(this.db.collection('questionSets').doc(set.id), { ...set, updatedAt: FieldValue.serverTimestamp() });
      tx.update(subjectRef, { topics, updatedAt: FieldValue.serverTimestamp() });
    });
  }

  async listNoteIds() {
    const s = await this.db.collection('notes').select().get();
    return s.docs.map((d) => d.id);
  }

  async saveNote(id, data) {
    await this.db.collection('notes').doc(id).set({ ...data, updatedAt: FieldValue.serverTimestamp() });
  }

  async listGuideIds() {
    const s = await this.db.collection('examGuides').select().get();
    return s.docs.map((d) => d.id);
  }

  async saveGuide(id, data) {
    await this.db.collection('examGuides').doc(id).set({ ...data, updatedAt: FieldValue.serverTimestamp() });
  }

  async listOpenDoubts(limit = 20) {
    const s = await this.db.collectionGroup('doubts').limit(500).get();
    return s.docs
      .filter((d) => d.get('status') === 'open')
      .slice(0, limit)
      .map((d) => ({ path: d.ref.path, text: d.get('text'), examId: d.get('examId'), topic: d.get('topic') }));
  }

  async answerDoubt(path, data) {
    await this.db.doc(path).update({ status: 'answered', ...data, answeredAt: FieldValue.serverTimestamp() });
  }

  async getDoc(collection, id) {
    const d = await this.db.collection(collection).doc(id).get();
    return d.exists ? d.data() : null;
  }

  async sendPush(message) {
    const { getMessaging } = await import('firebase-admin/messaging');
    return getMessaging().send(message);
  }

  async saveDoc(collection, id, data) {
    await this.db.collection(collection).doc(id).set({ ...data, updatedAt: FieldValue.serverTimestamp() });
  }

  async logRun(runId, data) {
    await this.db.collection('aiRuns').doc(runId).set({ ...data, finishedAt: FieldValue.serverTimestamp() });
  }
}

/** In-memory store with the same interface, for tests and --dry-run. */
export class MemoryStore {
  constructor() {
    this.exams = new Map();
    this.subjects = new Map(); // examId -> Map(id -> subject)
    this.sets = new Map();
    this.notes = new Map();
    this.runs = [];
  }
  async listExams() {
    return [...this.exams.entries()].map(([id, d]) => ({ id, ...d }));
  }
  async createExam(id, data) {
    if (this.exams.has(id)) throw new Error(`exam ${id} exists`);
    this.exams.set(id, data);
  }
  async setExamPublished(id, published) {
    const e = this.exams.get(id);
    if (!e) throw new Error(`exam ${id} missing`);
    e.published = published;
  }
  async listSubjects(examId) {
    return [...(this.subjects.get(examId) ?? new Map()).entries()].map(([id, d]) => ({ id, ...d }));
  }
  async saveSubjects(examId, subjects) {
    const m = this.subjects.get(examId) ?? new Map();
    for (const { id, ...d } of subjects) m.set(id, d);
    this.subjects.set(examId, m);
  }
  async listSetsForTopic(examId, subjectId, topicId) {
    return [...this.sets.entries()]
      .filter(([, s]) => s.examId === examId && s.subjectId === subjectId && s.topicId === topicId)
      .map(([id, s]) => ({ id, ...s }));
  }
  async publishSet(set, summary) {
    if (this.sets.has(set.id)) throw new Error(`set ${set.id} exists`);
    const subj = this.subjects.get(set.examId)?.get(set.subjectId);
    if (!subj) throw new Error(`subject ${set.subjectId} missing`);
    subj.topics = subj.topics.map((t) =>
      t.id === set.topicId ? { ...t, sets: [...(t.sets ?? []).filter((s) => s.id !== summary.id), summary] } : t,
    );
    this.sets.set(set.id, set);
  }
  async listNoteIds() {
    return [...this.notes.keys()];
  }
  async saveNote(id, data) {
    this.notes.set(id, data);
  }
  async listGuideIds() {
    return [...(this.guides ??= new Map()).keys()];
  }
  async listDeletionRequests() {
    return [...(this.deletionRequests ??= new Set())].map((id) => ({ id }));
  }
  async deleteUser(uid) {
    let n = 0;
    for (const m of [this.doubts, this.userDocs]) {
      for (const k of [...(m?.keys() ?? [])]) if (k === `users/${uid}` || k.startsWith(`users/${uid}/`)) { m.delete(k); n++; }
    }
    this.deletedAuth = [...(this.deletedAuth ?? []), uid];
    this.deletionRequests.delete(uid);
    return n;
  }
  async listOpenDoubts(limit = 20) {
    return [...(this.doubts ??= new Map()).entries()]
      .filter(([, d]) => d.status === 'open')
      .slice(0, limit)
      .map(([path, d]) => ({ path, text: d.text, examId: d.examId, topic: d.topic }));
  }
  async answerDoubt(path, data) {
    const d = this.doubts?.get(path);
    if (!d) throw new Error(`no doubt ${path}`);
    this.doubts.set(path, { ...d, status: 'answered', ...data });
  }
  async getDoc(collection, id) {
    return this.docs?.[collection]?.get(id) ?? null;
  }
  async sendPush(message) {
    (this.pushes ??= []).push(message);
    return `projects/test/messages/${this.pushes.length}`;
  }
  async saveDoc(collection, id, data) {
    ((this.docs ??= {})[collection] ??= new Map()).set(id, data);
  }
  async saveGuide(id, data) {
    (this.guides ??= new Map()).set(id, data);
  }
  async logRun(runId, data) {
    this.runs.push({ runId, ...data });
  }
}
