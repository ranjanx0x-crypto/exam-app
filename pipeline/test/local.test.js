import assert from 'node:assert/strict';
import { describe, test } from 'node:test';

import { importOne, localMeta, status } from '../src/local.js';
import { decode, decodeFields, encode, RestStore } from '../src/rest_store.js';
import { MemoryStore } from '../src/store.js';

const cfg = {
  examsPerCategory: 2,
  maxSubjects: 8,
  maxTopicsPerSubject: 10,
  maxSetsPerTopic: 3,
  questionsPerSet: 4,
  minQuestionsPerSet: 2,
  languages: ['en', 'or'],
};
const meta = localMeta('2026-12-14');

const q = (t, extra = {}) => ({ text: t, options: ['A', 'B', 'C', 'D'], correct_index: 2, explanation: 'why', ...extra });

describe('local import (Claude Code path)', () => {
  test('exams -> syllabus -> set, then status reflects it', async () => {
    const store = new MemoryStore();
    let s = await status(store, cfg, 5);
    assert.equal(s.examsNeeded.length, 4);

    assert.match(
      await importOne(store, cfg, {
        kind: 'exams',
        category: 'odisha_state',
        exams: [{ name_en: 'OSSC CGL', name_or: 'ଓଏସଏସସି ସିଜିଏଲ', description_en: 'd', description_or: 'ବ', conducting_body: 'OSSC' }],
      }, meta),
      /exams \+1 \(ossc-cgl\)/,
    );
    // Same name again is skipped, not duplicated.
    assert.match(
      await importOne(store, cfg, { kind: 'exams', category: 'odisha_state', exams: [{ name_en: 'ossc cgl', description_en: 'x' }] }, meta),
      /\+0/,
    );

    s = await status(store, cfg, 5);
    assert.deepEqual(s.syllabusNeeded.map((x) => x.examId), ['ossc-cgl']);

    await importOne(store, cfg, {
      kind: 'syllabus',
      examId: 'ossc-cgl',
      officialSourceFound: true,
      sources: ['https://www.ossc.gov.in/', 'javascript:alert(1)'],
      subjects: [{ name_en: 'General Studies', name_or: 'ସାଧାରଣ ଅଧ୍ୟୟନ', topics: [{ name_en: 'Odisha History', name_or: 'ଓଡ଼ିଶା ଇତିହାସ' }] }],
    }, meta);
    const exam = (await store.listExams())[0];
    assert.equal(exam.published, true);
    const [subj] = await store.listSubjects('ossc-cgl');
    assert.deepEqual(subj.sources, ['https://www.ossc.gov.in/']);
    assert.equal(subj.runId, 'cc-2026-12-14');

    s = await status(store, cfg, 5);
    assert.equal(s.slots.length, 2); // en + or for one topic
    assert.equal(s.slots[0].topicId, 'odisha-history');

    const out = await importOne(store, cfg, {
      kind: 'set',
      examId: 'ossc-cgl',
      subjectId: 'general-studies',
      topicId: 'odisha-history',
      language: 'or',
      questions: [q('ପ୍ରଶ୍ନ ୧?'), q('ପ୍ରଶ୍ନ ୨?'), q('bad', { correct_index: 9 }), q('ପ୍ରଶ୍ନ ୧?')],
    }, meta);
    assert.match(out, /--or-1: 2 published, 2 dropped/);

    s = await status(store, cfg, 5);
    const orSlot = s.slots.find((x) => x.language === 'or');
    assert.equal(orSlot.existingSets, 1);
    assert.deepEqual(orSlot.avoidQuestions, ['ପ୍ରଶ୍ନ ୧?', 'ପ୍ରଶ୍ନ ୨?']);
  });

  test('rejects unknown kind, exam, topic and disabled language', async () => {
    const store = new MemoryStore();
    await assert.rejects(importOne(store, cfg, { kind: 'nope' }, meta), /unknown kind/);
    await assert.rejects(importOne(store, cfg, { kind: 'set', examId: 'x' }, meta), /unknown exam/);
    await assert.rejects(
      importOne(store, cfg, { kind: 'exams', category: 'mars', exams: [] }, meta),
      /unknown category/,
    );
  });
});

describe('RestStore', () => {
  test('encode/decode round-trip', () => {
    const v = { a: 1, b: 1.5, c: 'ଓ', d: [true, null, { e: [] }] };
    assert.deepEqual(decode(encode(v)), v);
  });

  test('publishSet: transaction, create-only set, subject topics updated', async () => {
    const requests = [];
    const subjectDoc = {
      fields: {
        topics: encode([{ id: 't1', name: { en: 'T' }, sets: [] }]),
      },
    };
    const fakeFetch = async (url, init) => {
      requests.push({ url, method: init.method, body: init.body ? JSON.parse(init.body) : undefined });
      const json = url.endsWith(':beginTransaction')
        ? { transaction: 'tx1' }
        : init.method === 'GET'
          ? subjectDoc
          : {};
      return { ok: true, status: 200, json: async () => json };
    };
    const store = new RestStore({ projectId: 'p', fetchImpl: fakeFetch, tokenProvider: () => 'tok' });
    await store.publishSet(
      { id: 'set1', examId: 'e', subjectId: 's', topicId: 't1', questions: [{ id: 'q1' }] },
      { id: 'set1', title: { en: 'X' }, questionCount: 1, premium: false },
    );
    const commit = requests.find((r) => r.url.endsWith(':commit'));
    assert.equal(commit.body.transaction, 'tx1');
    const [setWrite, subjWrite] = commit.body.writes;
    assert.match(setWrite.update.name, /documents\/questionSets\/set1$/);
    assert.deepEqual(setWrite.currentDocument, { exists: false });
    assert.deepEqual(subjWrite.updateMask.fieldPaths, ['topics']);
    const topics = decodeFields(subjWrite.update.fields).topics;
    assert.equal(topics[0].sets[0].id, 'set1');
  });

  test('HTTP errors surface with status', async () => {
    const store = new RestStore({
      projectId: 'p',
      tokenProvider: () => 'tok',
      fetchImpl: async () => ({ ok: false, status: 403, json: async () => ({ error: { message: 'denied' } }) }),
    });
    await assert.rejects(store.listExams(), /403: denied/);
  });
});

describe('notes import', () => {
  const long = (s) => `## ${s}\n\n${'- key point about the topic. '.repeat(20)}`;
  async function seeded() {
    const store = new MemoryStore();
    await importOne(store, cfg, { kind: 'exams', category: 'odisha_state', exams: [{ name_en: 'OSSC CGL', description_en: 'd' }] }, meta);
    await importOne(store, cfg, {
      kind: 'syllabus',
      examId: 'ossc-cgl',
      subjects: [{ name_en: 'Maths', topics: [{ name_en: 'Percentage' }, { name_en: 'Ratio' }] }],
    }, meta);
    return store;
  }

  test('status lists topics without notes; import publishes both languages', async () => {
    const store = await seeded();
    let s = await status(store, cfg, 5);
    assert.deepEqual(s.notesNeeded.map((x) => x.topicId), ['percentage', 'ratio']);

    const out = await importOne(store, cfg, {
      kind: 'notes',
      examId: 'ossc-cgl',
      subjectId: 'maths',
      topicId: 'percentage',
      title_en: 'Percentage',
      title_or: 'ଶତକଡ଼ା',
      body_en: long('Basics'),
      body_or: long('ମୂଳ କଥା'),
      read_minutes: 7,
    }, meta);
    assert.match(out, /notes ossc-cgl--maths--percentage: 7 min read/);
    const note = store.notes.get('ossc-cgl--maths--percentage');
    assert.deepEqual(note.languages, ['en', 'or']);
    assert.equal(note.published, true);
    assert.equal(note.aiGenerated, true);
    assert.equal(note.title.or, 'ଶତକଡ଼ା');

    s = await status(store, cfg, 5);
    assert.deepEqual(s.notesNeeded.map((x) => x.topicId), ['ratio']);
  });

  test('rejects missing language, short or unsafe bodies, unknown topic', async () => {
    const store = await seeded();
    const base = { kind: 'notes', examId: 'ossc-cgl', subjectId: 'maths', topicId: 'ratio', title_en: 'R', title_or: 'ର', body_en: long('a'), body_or: long('b') };
    await assert.rejects(importOne(store, cfg, { ...base, body_or: undefined }, meta), /body_or too short/);
    await assert.rejects(importOne(store, cfg, { ...base, title_or: '' }, meta), /title_or required/);
    await assert.rejects(importOne(store, cfg, { ...base, body_en: `${long('a')}<script>x</script>` }, meta), /unsafe/);
    await assert.rejects(importOne(store, cfg, { ...base, topicId: 'nope' }, meta), /unknown topic/);
    assert.equal(store.notes.size, 0);
  });

  test('RestStore.saveNote writes notes/{id}', async () => {
    const requests = [];
    const store = new RestStore({
      projectId: 'p',
      tokenProvider: () => 'tok',
      fetchImpl: async (url, init) => {
        requests.push({ url, body: init.body ? JSON.parse(init.body) : undefined });
        return { ok: true, status: 200, json: async () => ({ documents: [{ name: 'x/notes/a--b--c', fields: {} }] }) };
      },
    });
    await store.saveNote('a--b--c', { examId: 'a' });
    assert.match(requests[0].body.writes[0].update.name, /documents\/notes\/a--b--c$/);
    assert.deepEqual(await store.listNoteIds(), ['a--b--c']);
    assert.match(requests[1].url, /mask\.fieldPaths=examId/);
  });
});
