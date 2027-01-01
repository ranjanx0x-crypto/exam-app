// Turns an official previous paper (PDF) into a test in the app.
//
//   node src/papers.js <examId> [--limit N] [--wait]
//   node src/papers.js publish <file.json>...   papers whose correct answers are marked in the paper itself
//
// Gemini copies the questions out of the PDF and answers them twice, separately.
// Only questions where both answers agree are kept: these papers have no answer
// key, and the app says so. Papers with marked answers need no AI: their questions
// are read from the PDF into content/papers/ and published as they are.
// PDFs too large for Gemini can have a smaller copy: content/papers/pdf/<paperId>.pdf. The set id goes into the pyq entry as testSetId.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

import { applyPyq } from './apply.js';
import { Gemini, MODELS, OutOfQuota, readKey } from './lessons.js';
import { defaultProjectId, RestStore } from './rest_store.js';
import { validateQuestion } from './validate.js';

const repo = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..');
const outDir = join(repo, 'content', 'papers');
/** Gemini takes 20 MB per request, and base64 adds a third. */
const MAX_PDF = 14e6;

export function parseJson(text) {
  const t = text.replace(/^```(?:json)?\s*|\s*```$/g, '');
  const json = t.slice(t.indexOf('['), t.lastIndexOf(']') + 1);
  try {
    return JSON.parse(json);
  } catch {
    // Gemini sometimes writes several arrays one after the other.
    return JSON.parse(json.replace(/\]\s*(?:```\s*(?:json)?\s*)?\[(?=\s*\{)/g, ','));
  }
}

/** Removes (A) to (D) or 1. to 4. only when all options carry their own label:
 * "(A) is true but (R) is false" and "(3) and (4)" are answers, not labels. */
export function stripLabels(options) {
  const label = /^\s*\(?([A-Da-d1-4])[).]\s+/;
  const own = options.every((o, i) => ['abcd'[i], String(i + 1)].includes(label.exec(o)?.[1].toLowerCase()));
  return own ? options.map((o) => o.replace(label, '')) : options;
}

/** Keeps questions that are complete and got the same answer both times. */
export function mergeAnswers(first, second) {
  const other = new Map(second.map((a) => [a.n, a.answer]));
  const kept = [];
  const dropped = [];
  const seen = new Set();
  for (const q of first) {
    try {
      if (seen.has(q.n)) throw new Error('number used twice');
      if (q.needsFigure) throw new Error('needs a figure');
      if (q.options?.length !== 4) throw new Error('not 4 options');
      if (![1, 2, 3, 4].includes(q.answer)) throw new Error('no answer');
      if (other.get(q.n) !== q.answer) throw new Error('answers differ');
      kept.push(validateQuestion({
        id: `q${q.n}`,
        text: q.question,
        options: stripLabels(q.options.map(String)),
        correctIndex: q.answer - 1,
        explanation: q.why,
      }));
      seen.add(q.n);
    } catch (e) {
      dropped.push(`${q.n}: ${e.message}`);
    }
  }
  return { kept, dropped };
}

/** Copies questions from..to. A refused or cut-off answer is asked again in smaller
 * parts; a small part that is still refused is copied without its reading passages. */
export async function copyRange(ask, from, to) {
  try {
    return await ask(to === Infinity ? `the multiple-choice questions numbered ${from} and above` : `the multiple-choice questions numbered ${from} to ${to}`);
  } catch (e) {
    if (!/RECITATION|MAX_TOKENS/.test(e.message)) throw e;
    if (to - from >= 20 && from <= 100) {
      const mid = to === Infinity ? from + 49 : from + Math.floor((to - from) / 2);
      return [...await copyRange(ask, from, mid), ...await copyRange(ask, mid + 1, to)];
    }
    if (!/RECITATION/.test(e.message)) throw e;
    return ask(`the multiple-choice questions numbered ${from} ${to === Infinity ? 'and above' : `to ${to}`}`, '. Leave out every question that belongs to a reading passage');
  }
}

export async function makeTest(ai, store, { pdf, examId, paperId, title }) {
  mkdirSync(outDir, { recursive: true });
  const out = join(outDir, `${paperId}.json`);
  if (!existsSync(out)) {
    const file = { inlineData: { mimeType: 'application/pdf', data: pdf.toString('base64') } };
    // In two halves: a whole paper with explanations is too long for one answer.
    const ask = async (part, extra = '') => parseJson(await ai.ask(
      'You copy exam papers exactly and answer them carefully. Output only JSON.',
      [file, { text: `Copy ${part} of this paper in English, in order, word for word. If a question depends on a passage, table or statement list, include that whole text in "question". Use \\n between statements and list items, plain text formulas, no markdown. JSON array: [{"n": question number, "question": "", "options": ["", "", "", ""], "answer": 1-4 (position of the right option, worked out by you; 0 if none is right or you are unsure), "why": "one or two short sentences: why it is right", "needsFigure": true only if it cannot be solved without a drawing}]. If there are none, output []${extra}` }],
    ));
    const first = [...await copyRange(ask, 1, 50), ...await copyRange(ask, 51, Infinity)];
    const second = parseJson(await ai.ask(
      'You solve exam papers. Work out each answer carefully. Output only JSON.',
      [file, { text: 'Solve every multiple-choice question of this paper. JSON array: [{"n": question number, "answer": 1-4 (position of the right option; 0 if none is right or you are unsure)}]' }],
    ));
    const { kept, dropped } = mergeAnswers(first, second);
    writeFileSync(out, JSON.stringify({ paperId, title, examId, model: ai.used, dropped, questions: kept }, null, 1));
  }
  const p = JSON.parse(readFileSync(out, 'utf8'));
  console.log(`${paperId}: ${p.questions.length} kept, ${p.dropped.length} left out (${p.dropped.slice(0, 5).join('; ')})`);
  if (p.questions.length < 30) return null;
  const id = `pyq--${paperId}`;
  await store.saveDoc('questionSets', id, {
    examId, subjectId: 'previous-papers', topicId: paperId, language: 'en', title: { en: p.title },
    questions: p.questions, questionCount: p.questions.length, premium: false, published: true, aiGenerated: true, model: p.model, runId: 'papers',
  });
  return { id, questions: p.questions.length };
}

/** Checks a paper with marked answers: { examId, paperId, title, year, paperUrl, answers: 'board', total, questions }. */
export function boardPaper(p) {
  if (p.answers !== 'board') throw new Error(`${p.paperId}: only for papers with marked answers`);
  if (!/^[a-z0-9-]{3,100}$/.test(p.paperId)) throw new Error(`bad paperId ${p.paperId}`);
  const questions = p.questions.map(validateQuestion);
  if (questions.length < 30) throw new Error(`${p.paperId}: only ${questions.length} questions`);
  if (new Set(questions.map((q) => q.id)).size !== questions.length) throw new Error(`${p.paperId}: question id used twice`);
  const id = `pyq--${p.paperId}`;
  return {
    id,
    set: {
      examId: p.examId, subjectId: 'previous-papers', topicId: p.paperId, language: 'en', title: { en: p.title },
      questions, questionCount: questions.length, premium: false, published: true, aiGenerated: false, runId: 'papers',
    },
    row: { year: p.year, title: p.title, status: 'copy', paperUrl: p.paperUrl, testSetId: id, testQuestions: questions.length, answers: 'board' },
  };
}

async function publishBoardPapers(files) {
  const store = new RestStore({ projectId: defaultProjectId(join(repo, '.firebaserc')) });
  const papers = files.map((f) => boardPaper(JSON.parse(readFileSync(f, 'utf8'))));
  await Promise.all(papers.map((p) => store.saveDoc('questionSets', p.id, p.set)));
  for (const examId of new Set(papers.map((p) => p.set.examId))) {
    const rows = papers.filter((p) => p.set.examId === examId).map((p) => p.row);
    const meta = { aiGenerated: false, runId: 'papers' };
    // applyPyq keeps the papers that are already listed.
    const r = await applyPyq(store, { id: examId }, { papers: rows }, meta);
    console.log(`LIVE ${examId}: ${rows.length} tests, ${r.total} papers listed`);
  }
}

/** Papers of the exam that have a PDF but no test yet. Papers with written answers or only in Odia are left out. */
const needsTest = (examId, p) => p.paperUrl && !p.testSetId && !/written answers|\(Odia\)|and Odia|all papers/.test(p.title)
  && (!examId.startsWith('odisha-civil-') || /prelim/i.test(p.title));


async function main([examId, ...flags]) {
  if (!examId) throw new Error('use: papers.js <examId> [--limit N] [--wait] | publish <files>');
  if (examId === 'publish') return publishBoardPapers(flags);
  const store = new RestStore({ projectId: defaultProjectId(join(repo, '.firebaserc')) });
  const ai = new Gemini({ key: readKey() });
  let left = flags.includes('--limit') ? Number(flags[flags.indexOf('--limit') + 1]) : 100;
  const skip = new Set();
  while (left > 0) {
    const { id: _, updatedAt: __, ...doc } = await store.getDoc('pyq', examId);
    const p = doc.papers.find((x) => needsTest(examId, x) && !skip.has(x.paperUrl));
    if (!p) break;
    skip.add(p.paperUrl);
    left--;
    try {
      const paperId = p.title.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
      const small = join(outDir, 'pdf', `${paperId}.pdf`);
      let pdf;
      if (existsSync(small)) {
        pdf = readFileSync(small);
      } else {
        const res = await fetch(p.paperUrl, { headers: { 'User-Agent': 'Mozilla/5.0' }, signal: AbortSignal.timeout(240000) });
        if (!res.ok) throw new Error(`PDF ${res.status}`);
        pdf = Buffer.from(await res.arrayBuffer());
      }
      if (pdf.length > MAX_PDF) throw new Error(`PDF has ${Math.round(pdf.length / 1e6)} MB, too large for Gemini: put a smaller copy in content/papers/pdf/`);
      const made = await makeTest(ai, store, { pdf, examId, paperId, title: p.title });
      if (!made) continue;
      p.testSetId = made.id;
      p.testQuestions = made.questions;
      await store.saveDoc('pyq', examId, doc);
      console.log(`LIVE ${made.id}`);
    } catch (e) {
      if (!(e instanceof OutOfQuota)) {
        console.log(`FAIL ${p.title}: ${e.message}`);
        continue;
      }
      console.log(`${flags.includes('--wait') ? 'WAIT' : 'STOP'} ${new Date().toLocaleString()} ${e.message}`);
      if (!flags.includes('--wait')) return;
      await new Promise((r) => setTimeout(r, 3600000));
      ai.models = [...MODELS];
      skip.delete(p.paperUrl);
      left++;
    }
  }
  console.log('DONE papers');
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  main(process.argv.slice(2)).catch((e) => {
    console.error(`ERROR ${e.message}`);
    process.exitCode = 1;
  });
}
