// Free content path: Claude Code (owner's Pro plan) writes JSON files into
// content/inbox/, this tool validates and publishes them with the Firebase CLI
// login on this PC.
//
//   node src/local.js status [--slots N] [--notes N]   what to generate next (JSON)
//   node src/local.js import [--no-push] [files...]  import files (default: content/inbox/*.json)
//   node src/local.js deletions              delete accounts users asked to delete
//   node src/local.js remind                 push "tomorrow" reminders (once a day)
import { mkdirSync, readdirSync, readFileSync, renameSync } from 'node:fs';
import { basename, dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

import { applyExamList, applyGuide, applyCalendar, applyNotes, applyPyq, pushMessages, applyQuestionSet, applySyllabus, applyTopics, guideStatus, nextWork, notesNeeded } from './apply.js';
import { applyGkChapter, applyGkDaily } from './gk.js';
import { defaultProjectId, RestStore } from './rest_store.js';
import { configFromEnv } from './run.js';

const repo = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..');
const inbox = join(repo, 'content', 'inbox');
const today = new Date().toISOString().slice(0, 10);

export function localMeta(date = today) {
  return { aiGenerated: true, model: 'claude-code-pro', runId: `cc-${date}` };
}

/** Compact work list for Claude Code, including questions to avoid repeating. */
export async function status(store, cfg, slotLimit, notesLimit = 4) {
  const w = await nextWork(store, cfg);
  const slots = [];
  for (const s of w.slots.slice(0, slotLimit)) {
    const existing = await store.listSetsForTopic(s.exam.id, s.subject.id, s.topic.id);
    slots.push({
      examId: s.exam.id,
      exam: s.exam.name?.en,
      subjectId: s.subject.id,
      subject: s.subject.name?.en,
      topicId: s.topic.id,
      topic: s.topic.name?.en,
      language: s.lang,
      existingSets: s.count,
      avoidQuestions: existing
        .filter((x) => x.language === s.lang)
        .flatMap((x) => (x.questions ?? []).map((q) => q.text))
        .slice(-40),
    });
  }
  return {
    examsNeeded: w.examsNeeded,
    syllabusNeeded: w.syllabusNeeded,
    slots,
    notesNeeded: (await notesNeeded(store)).slice(0, notesLimit),
    openDoubts: store.listOpenDoubts ? await store.listOpenDoubts(10) : [],
    ...(await guideStatus(store)),
    totalOpenSlots: w.slots.length,
    rules: {
      questionsPerSet: cfg.questionsPerSet,
      minQuestionsPerSet: cfg.minQuestionsPerSet,
      maxSubjects: cfg.maxSubjects,
      maxTopicsPerSubject: cfg.maxTopicsPerSubject,
      languages: cfg.languages,
    },
  };
}

async function findTopic(store, doc) {
  const exam = (await store.listExams()).find((e) => e.id === doc.examId);
  if (!exam) throw new Error(`unknown exam ${doc.examId}`);
  const subject = (await store.listSubjects(exam.id)).find((s) => s.id === doc.subjectId);
  if (!subject) throw new Error(`unknown subject ${doc.subjectId}`);
  const topic = (subject.topics ?? []).find((t) => t.id === doc.topicId);
  if (!topic) throw new Error(`unknown topic ${doc.topicId}`);
  return { exam, subject, topic };
}

/** Applies one parsed content file. Returns a one-line result. */
export async function importOne(store, cfg, doc, meta, { push = true, today: day = today } = {}) {
  switch (doc.kind) {
    case 'exams': {
      const ids = await applyExamList(store, { category: doc.category, exams: doc.exams ?? [] }, meta);
      return `exams +${ids.length} (${ids.join(', ') || 'none new'})`;
    }
    case 'syllabus': {
      const exam = (await store.listExams()).find((e) => e.id === doc.examId);
      if (!exam) throw new Error(`unknown exam ${doc.examId}`);
      const n = await applySyllabus(store, exam, doc, cfg, meta);
      return `syllabus ${doc.examId}: ${n} subjects`;
    }
    case 'topics': {
      const exam = (await store.listExams()).find((e) => e.id === doc.examId);
      if (!exam) throw new Error(`unknown exam ${doc.examId}`);
      const r = await applyTopics(store, exam, doc, cfg, meta);
      return `topics ${doc.examId}: +${r.added} in ${r.subjects} subjects`;
    }
    case 'notes': {
      const { exam, subject, topic } = await findTopic(store, doc);
      const r = await applyNotes(store, { exam, subject, topic, doc }, cfg, meta);
      return `notes ${r.id}: ${r.minutes} min read`;
    }
    case 'guide': {
      const exam = (await store.listExams()).find((e) => e.id === doc.examId);
      if (!exam) throw new Error(`unknown exam ${doc.examId}`);
      const r = await applyGuide(store, exam, doc, meta);
      return `guide ${r.id}: mock of ${r.questions} questions`;
    }
    case 'pyq': {
      const exam = (await store.listExams()).find((e) => e.id === doc.examId);
      if (!exam) throw new Error(`unknown exam ${doc.examId}`);
      const r = await applyPyq(store, exam, doc, meta);
      return `pyq ${r.id}: ${r.official}/${r.total} official`;
    }
    case 'calendar': {
      const exam = (await store.listExams()).find((e) => e.id === doc.examId);
      if (!exam) throw new Error(`unknown exam ${doc.examId}`);
      const r = await applyCalendar(store, exam, doc, meta);
      // Notify students of new upcoming events only (not old history).
      const fresh = r.added.filter((e) => e.date >= day);
      let sent = 0;
      if (push) {
        for (const e of fresh) {
          for (const m of pushMessages(exam.id, exam.name, e)) {
            await store.sendPush(m);
            sent++;
          }
        }
      }
      return `calendar ${r.id}: ${r.events.length} events, ${r.added.length} new, ${sent} pushes`;
    }
    case 'gkDaily': {
      const r = await applyGkDaily(store, doc, meta, { today: day });
      return `gkDaily ${r.id}: ${r.news} news, ${r.facts} facts, ${r.questions} questions`;
    }
    case 'gkChapter': {
      const r = await applyGkChapter(store, doc, meta);
      return `gkChapter ${r.id}: ${r.pages} pages`;
    }
    case 'doubtAnswers': {
      if (!Array.isArray(doc.answers) || doc.answers.length === 0 || doc.answers.length > 20) throw new Error('answers: 1-20 items');
      const open = new Set((await store.listOpenDoubts(500)).map((d) => d.path));
      let n = 0;
      for (const [i, a] of doc.answers.entries()) {
        if (typeof a.path !== 'string' || !/^users\/[^/]+\/doubts\/[^/]+$/.test(a.path)) throw new Error(`answers[${i}].path invalid`);
        if (!open.has(a.path)) continue; // already answered or deleted by the student
        const text = typeof a.answer === 'string' ? a.answer.trim() : '';
        if (text.length < 20 || text.length > 3000) throw new Error(`answers[${i}].answer must be 20-3000 chars`);
        await store.answerDoubt(a.path, { answer: text, aiGenerated: true, model: meta.model, runId: meta.runId });
        n++;
      }
      return `doubts answered: ${n}`;
    }
    case 'set': {
      const { exam, subject, topic } = await findTopic(store, doc);
      if (!cfg.languages.includes(doc.language)) throw new Error(`language ${doc.language} not enabled`);
      const r = await applyQuestionSet(
        store,
        { exam, subject, topic, lang: doc.language, questions: doc.questions ?? [], difficulty: doc.difficulty },
        cfg,
        meta,
      );
      return `set ${r.id} (${r.level}): ${r.kept} published, ${r.dropped} dropped`;
    }
    default:
      throw new Error(`unknown kind "${doc.kind}"`);
  }
}

/** Pushes "tomorrow" reminders for last dates, exams and admit cards. Run once a day. */
export async function remind(store, day = today) {
  const t = new Date(`${day}T00:00:00Z`);
  t.setUTCDate(t.getUTCDate() + 1);
  const tomorrow = t.toISOString().slice(0, 10);
  let sent = 0;
  for (const exam of await store.listExams()) {
    const cal = await store.getDoc('examCalendar', exam.id);
    if (!cal?.published) continue;
    for (const e of cal.events ?? []) {
      if (e.date !== tomorrow || !['lastDate', 'exam', 'admitCard'].includes(e.type)) continue;
      for (const m of pushMessages(exam.id, cal.examName ?? exam.name, e, { reminder: true })) {
        await store.sendPush(m);
        sent++;
      }
    }
  }
  return sent;
}

/** Deletes accounts whose owners asked for it in the app (deletionRequests/{uid}). */
export async function processDeletions(store) {
  const out = [];
  for (const r of await store.listDeletionRequests()) {
    if (!/^[A-Za-z0-9]{1,128}$/.test(r.id)) continue;
    out.push({ uid: r.id, docs: await store.deleteUser(r.id) });
  }
  return out;
}

async function main() {
  let [cmd, ...rest] = process.argv.slice(2);
  const cfg = configFromEnv();
  const store = new RestStore({ projectId: process.env.FIREBASE_PROJECT || defaultProjectId(join(repo, '.firebaserc')) });

  if (cmd === 'status') {
    const i = rest.indexOf('--slots');
    const limit = i >= 0 ? Number(rest[i + 1]) : 6;
    const n = rest.indexOf('--notes');
    const notes = n >= 0 ? Number(rest[n + 1]) : 4;
    console.log(JSON.stringify(await status(store, cfg, limit, notes), null, 2));
    return;
  }
  if (cmd === 'deletions') {
    const r = await processDeletions(store);
    console.log(`accounts deleted: ${r.length}${r.length ? ` (${r.map((x) => `${x.docs} docs`).join(', ')})` : ''}`);
    return;
  }
  if (cmd === 'remind') {
    console.log(`reminders sent: ${await remind(store)}`);
    return;
  }
  if (cmd === 'import') {
    const push = !rest.includes('--no-push');
    rest = rest.filter((a) => a !== '--no-push');
    mkdirSync(inbox, { recursive: true });
    const files = rest.length
      ? rest.map((f) => resolve(f))
      : readdirSync(inbox).filter((f) => f.endsWith('.json')).sort().map((f) => join(inbox, f));
    if (!files.length) {
      console.log('Nothing to import (content/inbox is empty).');
      return;
    }
    const doneDir = join(repo, 'content', 'imported', today);
    const failDir = join(repo, 'content', 'failed', today);
    let failures = 0;
    for (const f of files) {
      try {
        const doc = JSON.parse(readFileSync(f, 'utf8').replace(/^﻿/, ''));
        console.log(`OK   ${basename(f)}: ${await importOne(store, cfg, doc, localMeta(), { push })}`);
        mkdirSync(doneDir, { recursive: true });
        renameSync(f, join(doneDir, basename(f)));
      } catch (e) {
        failures++;
        console.log(`FAIL ${basename(f)}: ${e.message}`);
        mkdirSync(failDir, { recursive: true });
        renameSync(f, join(failDir, basename(f)));
      }
    }
    await store.logRun(`cc-${new Date().toISOString().replace(/[:.]/g, '-')}`, {
      model: 'claude-code-pro',
      files: files.length,
      failures,
    });
    if (failures) process.exitCode = 1;
    return;
  }
  console.error('Usage: node src/local.js status [--slots N] | import [--no-push] [files...] | remind | deletions');
  process.exitCode = 2;
}

if (process.argv[1] && fileURLToPath(import.meta.url) === resolve(process.argv[1])) {
  main().catch((e) => {
    console.error(e.message);
    process.exit(1);
  });
}
