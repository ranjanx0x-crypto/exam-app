import assert from 'node:assert/strict';
import { describe, test } from 'node:test';

import { applyPractice } from '../src/apply.js';
import { importOne, localMeta, processDeletions, remind, status } from '../src/local.js';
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
    assert.match(out, /--or-1 \(medium\): 2 published, 2 dropped/);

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

describe('difficulty and exam guide', () => {
  async function seeded() {
    const store = new MemoryStore();
    await importOne(store, cfg, { kind: 'exams', category: 'odisha_state', exams: [{ name_en: 'OSSC CGL', description_en: 'd' }] }, meta);
    await importOne(store, cfg, {
      kind: 'syllabus',
      examId: 'ossc-cgl',
      subjects: [
        { name_en: 'Maths', topics: [{ name_en: 'Percentage' }] },
        { name_en: 'GK', topics: [{ name_en: 'History' }] },
      ],
    }, meta);
    return store;
  }
  const guide = (over = {}) => ({
    kind: 'guide',
    examId: 'ossc-cgl',
    officialSourceFound: true,
    sources: ['https://www.ossc.gov.in/'],
    overview_en: 'Group B posts',
    overview_or: 'ଗ୍ରୁପ ବି',
    eligibility: [{ label_en: 'Age', label_or: 'ବୟସ', value_en: '21-38', value_or: '୨୧-୩୮' }],
    stages: [{ name_en: 'Prelims', detail_en: 'Screening', name_or: 'ପ୍ରାରମ୍ଭିକ', detail_or: 'ଛଟେଇ' }],
    papers: [{ name_en: 'Prelims', duration_minutes: 150, total_marks: 200, negative_en: '0.25 per wrong',
      sections: [{ name_en: 'GS', questions: 100, marks: 200 }] }],
    focus: [{ subjectId: 'maths', note_en: 'Arithmetic' }],
    mock: { name_en: 'Prelims mock', duration_minutes: 150, marks_per_question: 2, negative_mark: 0.5,
      difficulty: { easy: 20, medium: 40, hard: 40 },
      sections: [{ name_en: 'Maths', questions: 50, subjectIds: ['maths'] }, { name_en: 'GK', questions: 50, subjectIds: ['gk'] }] },
    ...over,
  });

  test('question difficulty is stored; set level is the most common', async () => {
    const store = await seeded();
    const out = await importOne(store, cfg, {
      kind: 'set', examId: 'ossc-cgl', subjectId: 'maths', topicId: 'percentage', language: 'en', difficulty: 'hard',
      questions: [q('one?'), q('two?'), q('three?', { difficulty: 'easy' })],
    }, meta);
    assert.match(out, /\(hard\): 3 published/);
    const set = store.sets.get('ossc-cgl--percentage--en-1');
    assert.deepEqual(set.questions.map((x) => x.difficulty), ['hard', 'hard', 'easy']);
    assert.equal(set.level, 'hard');
    assert.match(set.title.en, /\(Hard\)$/);
    const [maths] = await store.listSubjects('ossc-cgl');
    assert.equal(maths.topics[0].sets[0].level, 'hard');
    await assert.rejects(importOne(store, cfg, {
      kind: 'set', examId: 'ossc-cgl', subjectId: 'maths', topicId: 'percentage', language: 'en', difficulty: 'insane', questions: [q('x?'), q('y?')],
    }, meta), /bad difficulty/);
  });

  test('U+FFFD questions are dropped', async () => {
    const store = await seeded();
    const out = await importOne(store, cfg, {
      kind: 'set', examId: 'ossc-cgl', subjectId: 'maths', topicId: 'percentage', language: 'or',
      questions: [q('ଭଲ?'), q('ଭଲ ୨?'), q('ଭ�ଲ?')],
    }, meta);
    assert.match(out, /2 published, 1 dropped/);
  });

  test('guide import, status lists missing guides and bank size', async () => {
    const store = await seeded();
    let s = await status(store, cfg, 1);
    assert.deepEqual(s.guidesNeeded.map((g) => g.examId), ['ossc-cgl']);
    assert.equal(s.bank[0].questions, 0);
    assert.match(await importOne(store, cfg, guide(), meta), /guide ossc-cgl: mock of 100 questions/);
    const g = store.guides.get('ossc-cgl');
    assert.equal(g.published, true);
    assert.equal(g.mock.negativeMark, 0.5);
    assert.deepEqual(g.mock.sections[1].subjectIds, ['gk']);
    assert.equal(g.eligibility[0].value.or, '୨୧-୩୮');
    s = await status(store, cfg, 1);
    assert.deepEqual(s.guidesNeeded, []);
  });

  test('guide rejects unknown subjects, bad numbers, broken text', async () => {
    const store = await seeded();
    const bad = guide();
    bad.mock.sections[0].subjectIds = ['nope'];
    await assert.rejects(importOne(store, cfg, bad, meta), /unknown subject nope/);
    await assert.rejects(importOne(store, cfg, guide({ focus: [{ subjectId: 'x', note_en: 'n' }] }), meta), /unknown subject x/);
    const long = guide();
    long.mock.duration_minutes = 0;
    await assert.rejects(importOne(store, cfg, long, meta), /duration_minutes/);
    await assert.rejects(importOne(store, cfg, guide({ overview_en: 'a�' }), meta), /U\+FFFD/);
    await assert.rejects(importOne(store, cfg, guide({ examId: 'none' }), meta), /unknown exam/);
  });
});

describe('previous year papers', () => {
  async function seeded() {
    const store = new MemoryStore();
    await importOne(store, cfg, { kind: 'exams', category: 'odisha_state', exams: [{ name_en: 'OSSC CGL', description_en: 'd' }] }, meta);
    return store;
  }
  const pyq = (papers) => ({ kind: 'pyq', examId: 'ossc-cgl', checkedOn: '2026-12-15', papers });

  test('imports official links and honest not-published rows', async () => {
    const store = await seeded();
    const r = await importOne(store, cfg, pyq([
      { year: 2024, title: 'CGL 2024', status: 'official', keyUrl: 'https://www.ossc.gov.in/key.pdf', note: ' n ' },
      { year: 2023, title: 'CGL 2023', status: 'not_published' },
    ]), meta);
    assert.match(r, /pyq ossc-cgl: 1\/2 official/);
    const d = store.docs.pyq.get('ossc-cgl');
    assert.equal(d.published, true);
    assert.equal(d.papers[0].keyUrl, 'https://www.ossc.gov.in/key.pdf');
    assert.equal(d.papers[0].note, 'n');
    assert.equal(d.papers[1].paperUrl, undefined);
  });

  test('a copy may be a Drive file, keeps its test, and stays when a new list leaves it out', async () => {
    const store = await seeded();
    store.getDoc ??= async (c, id) => store.docs[c].get(id) ?? null;
    const drive = 'https://drive.google.com/uc?export=download&id=1xLmQMhp51OofT_dFkM0LXEsiZhyWYOEz';
    const copy = { year: 2022, title: 'CGL 2021', status: 'copy', paperUrl: drive, testSetId: 'pyq--cgl-2021', testQuestions: 195, answers: 'board' };
    await importOne(store, cfg, pyq([copy]), meta);
    await importOne(store, cfg, pyq([{ year: 2025, title: 'CGL 2025', status: 'not_found' }]), meta);
    assert.deepEqual(store.docs.pyq.get('ossc-cgl').papers[1], copy);
    await assert.rejects(importOne(store, cfg, pyq([{ ...copy, status: 'official' }]), meta), /not an official/);
    await assert.rejects(importOne(store, cfg, pyq([{ ...copy, paperUrl: 'https://drive.google.com/file/d/x/view' }]), meta), /not an official/);
  });

  test('a Chakiri Sathi practice paper is listed apart from real papers and survives a new list', async () => {
    const store = await seeded();
    store.getDoc ??= async (c, id) => store.docs[c].get(id) ?? null;
    await importOne(store, cfg, pyq([{ year: 2025, title: 'CGL 2025', status: 'not_found' }]), meta);
    const q = (id) => ({ id, text: `t ${id}`, options: ['a', 'b', 'c', 'd'], correctIndex: 1, explanation: 'e' });
    const doc = {
      examId: 'ossc-cgl', paperId: 'ossc-cgl-1', title: { en: 'Chakiri Sathi Practice Paper 1' },
      sections: [{ name: { en: 'GK' }, questions: 2 }], sets: { en: [q('q1'), q('q2')], or: [q('q1'), q('q2')] },
    };
    await applyPractice(store, doc, meta);
    await applyPractice(store, doc, meta);
    await importOne(store, cfg, pyq([{ year: 2024, title: 'CGL 2024', status: 'not_found' }]), meta);
    const d = store.docs.pyq.get('ossc-cgl');
    assert.equal(d.practice.length, 1);
    assert.ok(!JSON.stringify(d.papers).includes('Practice'));
    assert.equal(store.docs.questionSets.get(d.practice[0].sets.or).questions.length, 2);
    await assert.rejects(applyPractice(store, { ...doc, sets: { en: [q('q1')] } }, meta), /add up to 2/);
  });

  test('rejects unofficial or insecure links, official without link, unknown exam', async () => {
    const store = await seeded();
    const bad = [
      [{ year: 2024, title: 't', status: 'official', paperUrl: 'https://someblog.com/paper.pdf' }],
      [{ year: 2024, title: 't', status: 'official', paperUrl: 'http://ossc.gov.in/a.pdf' }],
      [{ year: 2024, title: 't', status: 'official' }],
      [{ year: 2024, title: 't', status: 'maybe' }],
      Array.from({ length: 61 }, (_, i) => ({ year: 2020 + (i % 6), title: 't', status: 'not_found' })),
    ];
    for (const papers of bad) await assert.rejects(importOne(store, cfg, pyq(papers), meta));
    await assert.rejects(importOne(store, cfg, { ...pyq([]), examId: 'nope' }, meta), /unknown exam/);
  });
});

describe('exam calendar + push', () => {
  async function seeded() {
    const store = new MemoryStore();
    await importOne(store, cfg, { kind: 'exams', category: 'odisha_state', exams: [{ name_en: 'OSSC CGL', name_or: 'ଓଏସଏସସି', description_en: 'd' }] }, meta);
    return store;
  }
  const ev = (type, date, title = `${type} ${date}`) => ({ type, date, title, title_or: `ଓ ${title}`, sourceUrl: 'https://www.ossc.gov.in/n.pdf' });
  const cal = (events) => ({ kind: 'calendar', examId: 'ossc-cgl', checkedOn: '2026-12-15', events });

  test('imports, pushes only new upcoming events, per language topic', async () => {
    const store = await seeded();
    const r1 = await importOne(store, cfg, cal([ev('notification', '2026-12-01'), ev('lastDate', '2026-12-30')]), meta, { today: '2026-12-15' });
    assert.match(r1, /2 events, 2 new, 2 pushes/);
    assert.deepEqual(store.pushes.map((m) => m.topic), ['exam-ossc-cgl-en', 'exam-ossc-cgl-or']);
    assert.match(store.pushes[1].notification.body, /ଶେଷ ତାରିଖ/);
    const r2 = await importOne(store, cfg, cal([ev('notification', '2026-12-01'), ev('lastDate', '2026-12-30'), ev('exam', '2027-01-20')]), meta, { today: '2026-12-15', push: false });
    assert.match(r2, /3 events, 1 new, 0 pushes/);
    assert.equal(store.docs.examCalendar.get('ossc-cgl').events[0].title.or, 'ଓ notification 2026-12-01');
  });

  test('keeps brief, PDF and apply link; rejects unofficial ones', async () => {
    const store = await seeded();
    const e = { ...ev('lastDate', '2026-12-30'), brief: 'Graduates can apply.', brief_or: 'ସ୍ନାତକ', pdfUrl: 'https://ossc.gov.in/a.pdf', applyUrl: 'https://ossc.gov.in/apply' };
    await importOne(store, cfg, cal([e]), meta, { push: false });
    const saved = store.docs.examCalendar.get('ossc-cgl').events[0];
    assert.deepEqual(saved.brief, { en: 'Graduates can apply.', or: 'ସ୍ନାତକ' });
    assert.equal(saved.pdfUrl, e.pdfUrl);
    assert.equal(saved.applyUrl, e.applyUrl);
    for (const k of ['pdfUrl', 'applyUrl']) {
      await assert.rejects(importOne(store, cfg, cal([{ ...e, [k]: 'https://blog.example.com/a.pdf' }]), meta), /official/);
    }
  });

  test('rejects unofficial source, bad date, bad type', async () => {
    const store = await seeded();
    await assert.rejects(importOne(store, cfg, cal([{ ...ev('exam', '2027-01-01'), sourceUrl: 'https://news.example.com/x' }]), meta), /official/);
    await assert.rejects(importOne(store, cfg, cal([ev('exam', '2027-13-45')]), meta), /YYYY-MM-DD/);
    await assert.rejects(importOne(store, cfg, cal([ev('party', '2027-01-01')]), meta), /type/);
  });

  test('remind pushes tomorrow\'s last dates/exams only', async () => {
    const store = await seeded();
    await importOne(store, cfg, cal([ev('lastDate', '2026-12-16'), ev('result', '2026-12-16'), ev('exam', '2026-12-20')]), meta, { push: false });
    assert.equal(await remind(store, '2026-12-15'), 2);
    assert.match(store.pushes[0].notification.body, /^Tomorrow/);
  });
});

describe('doubts', () => {
  test('status lists open doubts; answers only open ones; validates', async () => {
    const store = new MemoryStore();
    store.doubts = new Map([
      ['users/u1/doubts/a', { text: 'Why 25%?', status: 'open', examId: 'ossc-cgl' }],
      ['users/u2/doubts/b', { text: 'Old', status: 'answered', answer: 'x' }],
    ]);
    const s = await status(store, cfg, 0, 0);
    assert.deepEqual(s.openDoubts.map((d) => d.path), ['users/u1/doubts/a']);
    const ans = 'One out of four equal parts is 25 percent.';
    const r = await importOne(store, cfg, { kind: 'doubtAnswers', answers: [
      { path: 'users/u1/doubts/a', answer: ans },
      { path: 'users/u2/doubts/b', answer: ans },
    ] }, meta);
    assert.equal(r, 'doubts answered: 1');
    assert.equal(store.doubts.get('users/u1/doubts/a').answer, ans);
    assert.equal(store.doubts.get('users/u2/doubts/b').answer, 'x');
    await assert.rejects(importOne(store, cfg, { kind: 'doubtAnswers', answers: [{ path: 'exams/x', answer: ans }] }, meta), /path/);
    store.doubts.set('users/u1/doubts/c', { text: 'q', status: 'open' });
    await assert.rejects(importOne(store, cfg, { kind: 'doubtAnswers', answers: [{ path: 'users/u1/doubts/c', answer: 'short' }] }, meta), /20-3000/);
  });
});

describe('account deletion', () => {
  test('deletes only requested users, then the request', async () => {
    const store = new MemoryStore();
    store.doubts = new Map([
      ['users/u1/doubts/a', { text: 'q', status: 'open' }],
      ['users/u2/doubts/b', { text: 'q', status: 'open' }],
    ]);
    store.deletionRequests = new Set(['u1', 'bad/id']);
    const r = await processDeletions(store);
    assert.deepEqual(r.map((x) => x.uid), ['u1']);
    assert.deepEqual([...store.doubts.keys()], ['users/u2/doubts/b']);
    assert.deepEqual(store.deletedAuth, ['u1']);
    assert.deepEqual([...store.deletionRequests], ['bad/id']);
  });
});

describe('topics (book-style chapters)', () => {
  test('adds chapters to an existing syllabus, keeps old topics, skips duplicates', async () => {
    const store = new MemoryStore();
    await importOne(store, cfg, { kind: 'exams', category: 'odisha_state', exams: [{ name_en: 'OSSC CGL', description_en: 'd' }] }, meta);
    await importOne(store, cfg, {
      kind: 'syllabus', examId: 'ossc-cgl',
      subjects: [{ name_en: 'General Studies', name_or: 'ସାଧାରଣ ଅଧ୍ୟୟନ', topics: [{ name_en: 'Odisha History', name_or: 'ଓଡ଼ିଶା ଇତିହାସ' }] }],
    }, meta);
    await assert.rejects(importOne(store, cfg, { kind: 'topics', examId: 'nope', subjects: [] }, meta), /unknown exam/);


    assert.match(
      await importOne(store, cfg, {
        kind: 'topics',
        examId: 'ossc-cgl',
        subjects: [
          { name_en: 'General Studies', topics: [{ name_en: 'Odisha History' }, { name_en: 'Odisha Geography', name_or: 'ଓଡ଼ିଶା ଭୂଗୋଳ' }] },
          { name_en: 'Reasoning', name_or: 'ତର୍କ', topics: [{ name_en: 'Series', name_or: 'ଶ୍ରେଣୀ' }] },
        ],
      }, meta),
      /\+2 in 2 subjects/,
    );
    const subs = await store.listSubjects('ossc-cgl');
    assert.deepEqual(subs.map((x) => x.id), ['general-studies', 'reasoning']);
    assert.deepEqual(subs[0].topics.map((t) => t.id), ['odisha-history', 'odisha-geography']);
  });
});
