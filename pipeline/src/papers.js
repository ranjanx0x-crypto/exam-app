// Turns an official previous paper (PDF) into a test in the app.
//
//   node src/papers.js <examId> [--limit N] [--wait]
//
// Gemini copies the questions out of the PDF and answers them twice, separately.
// Only questions where both answers agree are kept: the board gives no answer
// key, and the app says so. The set id goes into the pyq entry as testSetId.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

import { Gemini, MODELS, OutOfQuota, readKey } from './lessons.js';
import { defaultProjectId, RestStore } from './rest_store.js';
import { validateQuestion } from './validate.js';

const repo = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..');
const outDir = join(repo, 'content', 'papers');

export function parseJson(text) {
  const t = text.replace(/^```(?:json)?\s*|\s*```$/g, '');
  return JSON.parse(t.slice(t.indexOf('['), t.lastIndexOf(']') + 1));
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
        options: q.options.map((o) => String(o).replace(/^\s*\(?[A-Da-d1-4][).]\s+/, '')),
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

export async function makeTest(ai, store, { pdf, examId, paperId, title }) {
  mkdirSync(outDir, { recursive: true });
  const out = join(outDir, `${paperId}.json`);
  if (!existsSync(out)) {
    const file = { inlineData: { mimeType: 'application/pdf', data: pdf.toString('base64') } };
    // In two halves: a whole paper with explanations is too long for one answer.
    const copy = async (part) => parseJson(await ai.ask(
      'You copy exam papers exactly and answer them carefully. Output only JSON.',
      [file, { text: `Copy ${part} of this paper in English, in order, word for word. If a question depends on a passage, table or statement list, include that whole text in "question". Use \\n between statements and list items, plain text formulas, no markdown. JSON array: [{"n": question number, "question": "", "options": ["", "", "", ""], "answer": 1-4 (position of the right option, worked out by you; 0 if none is right or you are unsure), "why": "one or two short sentences: why it is right", "needsFigure": true only if it cannot be solved without a drawing}]. If there are none, output []` }],
    ));
    const first = [...await copy('the multiple-choice questions numbered 1 to 50'), ...await copy('the multiple-choice questions numbered 51 and above')];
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
  return id;
}

/** Every prelims paper of the exam that has a PDF but no test yet. */
async function main([examId, ...flags]) {
  if (!examId) throw new Error('use: papers.js <examId> [--limit N] [--wait]');
  const store = new RestStore({ projectId: defaultProjectId(join(repo, '.firebaserc')) });
  const ai = new Gemini({ key: readKey() });
  let left = flags.includes('--limit') ? Number(flags[flags.indexOf('--limit') + 1]) : 100;
  const skip = new Set();
  while (left > 0) {
    const { id: _, updatedAt: __, ...doc } = await store.getDoc('pyq', examId);
    const p = doc.papers.find((x) => x.paperUrl && !x.testSetId && /prelim/i.test(x.title) && !skip.has(x.paperUrl));
    if (!p) break;
    skip.add(p.paperUrl);
    left--;
    try {
      const res = await fetch(p.paperUrl, { headers: { 'User-Agent': 'Mozilla/5.0' }, signal: AbortSignal.timeout(240000) });
      if (!res.ok) throw new Error(`PDF ${res.status}`);
      const paperId = p.title.toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
      const id = await makeTest(ai, store, { pdf: Buffer.from(await res.arrayBuffer()), examId, paperId, title: p.title });
      if (!id) continue;
      p.testSetId = id;
      await store.saveDoc('pyq', examId, doc);
      console.log(`LIVE ${id}`);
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
