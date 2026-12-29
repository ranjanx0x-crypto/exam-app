import http from 'node:http';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

import { Gemini, groupJobs, lessonProblem, OutOfQuota, tidy, writeLesson, patientFetch, readOutlines, chapterJobs, publishLesson } from '../src/lessons.js';

const sample = (l) => readFileSync(new URL(`../../content/lessons/percentage.${l}.md`, import.meta.url), 'utf8').replace(/\r/g, '').trim();
const reply = (status, body) => ({ ok: status === 200, status, text: async () => (status === 200 ? `data: ${JSON.stringify(body)}\n\n` : JSON.stringify(body)) });
const say = (text) => reply(200, { candidates: [{ finishReason: 'STOP', content: { parts: [{ text }] } }] });
const daily = reply(429, { error: { message: 'quota', details: [{ quotaId: 'GenerateRequestsPerDayPerProject' }] } });

test('the sample lessons pass, short or wrong ones do not', () => {
  assert.equal(lessonProblem(sample('en'), 'en'), null);
  assert.equal(lessonProblem(sample('or'), 'or'), null);
  assert.match(lessonProblem('# One\nshort', 'en'), /pages/);
  assert.match(lessonProblem(sample('en').replace(/# Key takeaways/, '# End'), 'en'), /takeaways/);
  assert.match(lessonProblem(sample('en'), 'or'), /last page|Odia/);
});

test('daily limit moves to the next model, then stops; key stays out of the URL', async () => {
  const urls = [];
  const ai = new Gemini({ key: 'k', models: ['a', 'b'], sleep: async () => {}, fetchImpl: async (u) => (urls.push(u), u.includes('/a:') ? daily : say('hi')) });
  assert.equal(await ai.ask('s', 'p'), 'hi');
  assert.equal(ai.used, 'b');
  assert.ok(urls.every((u) => !u.includes('key')));
  const empty = new Gemini({ key: 'k', models: ['a'], sleep: async () => {}, fetchImpl: async () => daily });
  await assert.rejects(empty.ask('s', 'p'), OutOfQuota);
});

test('a bad key and a cut-off answer are errors', async () => {
  const bad = new Gemini({ key: 'k', fetchImpl: async () => reply(400, { error: { message: 'API key not valid' } }) });
  await assert.rejects(bad.ask('s', 'p'), /refused the key/);
  const cut = new Gemini({ key: 'k', fetchImpl: async () => reply(200, { candidates: [{ finishReason: 'MAX_TOKENS', content: { parts: [{ text: 'x' }] } }] }) });
  await assert.rejects(cut.ask('s', 'p'), /incomplete/);
});

test('mistakes found by the check are corrected, or the lesson is held back', async () => {
  const job = { topic: 'T', subject: 'S', exams: ['E'] };
  const parts = { rules: 'r', sampleEn: 's', sampleOr: 's' };
  const run = (answers) => writeLesson({ used: 'm', ask: async () => answers.shift() }, job, parts);
  const done = await run([sample('en'), '1. 2+2 is 4', sample('en'), 'OK', sample('or')]);
  assert.equal(done.or, sample('or'));
  await assert.rejects(run([sample('en'), 'wrong', sample('en'), 'still wrong']), (e) => e.review.startsWith('still wrong'));
});

test('exams share a lesson only when id and name match; current affairs are skipped', () => {
  const t = (id, en) => ({ id, name: { en, or: en } });
  const ex = (id, topics) => ({ exam: { id, name: { en: id } }, subjects: [{ id: 's', name: { en: 'S' }, topics }] });
  const jobs = groupJobs([ex('a', [t('x', 'Ratio'), t('c', 'Current Affairs')]), ex('b', [t('x', 'Ratio')]), ex('c', [t('x', 'Ratio and age')])]);
  assert.equal(jobs.length, 2);
  assert.equal(jobs[0].targets.length, 2);
});

test('formatting the app cannot show is cleaned before publishing', () => {
  assert.equal(tidy('# P\n\nT = 1\nSI = `2`\n---\n1. **Q `x`**\n   work\n   more\n- a\n  - b'), '# P\n\nT = 1\n\nSI = 2\n1. **Q x**\n   work\n\n   more\n- a\n  - b');
  assert.equal(tidy(sample('en')), sample('en'));
  assert.equal(tidy(sample('or')), sample('or'));
});

test('the patient connection returns the status and whole text, and reports a lost connection', async () => {
  const server = http.createServer((req, res) => {
    if (req.url === '/drop') return req.socket.destroy();
    res.writeHead(429);
    res.write('data: ');
    setTimeout(() => res.end('ଓଡ଼ିଆ'), 50);
  });
  await new Promise((r) => server.listen(0, '127.0.0.1', r));
  const base = `http://127.0.0.1:${server.address().port}`;
  const res = await patientFetch(`${base}/x`, { method: 'POST', body: 'ଓଡ଼ିଆ' });
  assert.deepEqual([res.ok, res.status, await res.text()], [false, 429, 'data: ଓଡ଼ିଆ']);
  await assert.rejects(patientFetch(`${base}/drop`), /socket hang up|ECONNRESET/);
  server.close();
});

test('a chapter plan is checked topic by topic and becomes one job per chapter', () => {
  const c = (en) => ({ en, or: 'ଅଧ୍ୟାୟ', covers: 'x, y' });
  const got = readOutlines('```json\n' + JSON.stringify({ a: [c('A1'), c('A2')], b: [{ en: 'B', or: 'not odia', covers: 'x' }], z: [c('Z')] }) + '\n```', ['a', 'b']);
  assert.deepEqual(Object.keys(got), ['a']);
  const job = { key: 'a', topic: 'A', targets: [] };
  assert.deepEqual(chapterJobs(job, got.a).map((j) => [j.key, j.chapter]), [['a--c1', 1], ['a--c2', 2]]);
  assert.deepEqual(chapterJobs(job, [c('one')]), [job]);
});

test('chapter 1 is the topic note and lists the ready chapters; others are saved beside it', async () => {
  const saved = {};
  const pages = [];
  const topic = { id: 't', name: { en: 'T', or: 'T' } };
  const store = {
    listExams: async () => [{ id: 'e', name: { en: 'E' } }],
    listSubjects: async () => [{ id: 's', name: { en: 'S' }, topics: [topic] }],
    saveNote: async (id, d) => { saved[id] = d; },
    setLessonPages: async (e, s, t, n) => { pages.push([e, s, t, n]); },
  };
  const outline = [1, 2, 3].map((n) => ({ en: `C${n}`, or: `ଅ${n}`, covers: 'x' }));
  const [c1, , c3] = chapterJobs({ key: 't', topic: 'T', topicOr: 'T', targets: [{ examId: 'e', subjectId: 's', topicId: 't' }] }, outline);
  const lesson = { en: 'word '.repeat(100), or: 'ଶବ୍ଦ '.repeat(100), model: 'm' };
  await publishLesson(store, { languages: ['en', 'or'] }, c3, lesson);
  await publishLesson(store, { languages: ['en', 'or'] }, c1, lesson, [1, 3], 21);
  assert.deepEqual(pages, [['e', 's', 't', 21]]); // only the topic itself, all chapters together
  assert.deepEqual(Object.keys(saved).sort(), ['e--s--t', 'e--s--t--c3']);
  assert.deepEqual(saved['e--s--t'].chapters.map((c) => [c.topicId, c.title.en]), [['t', 'C1'], ['t--c3', 'C3']]);
  assert.equal(saved['e--s--t--c3'].title.en, 'C3');
  assert.equal(saved['e--s--t--c3'].chapters, undefined);
});
