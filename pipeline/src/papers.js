// Turns an official previous paper (PDF) into a test in the app.
//
//   node src/papers.js <file.pdf> <examId> <paper id> "<title>"
//
// Gemini copies the questions out of the PDF and answers them twice, separately.
// Only questions where both answers agree are kept: the board gives no answer
// key, and the app says so. The set id goes into the pyq entry as testSetId.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

import { Gemini, readKey } from './lessons.js';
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

async function main([file, examId, paperId, title]) {
  if (!title) throw new Error('use: papers.js <file.pdf> <examId> <paper id> "<title>"');
  mkdirSync(outDir, { recursive: true });
  const out = join(outDir, `${paperId}.json`);
  if (!existsSync(out)) {
    const pdf = { inlineData: { mimeType: 'application/pdf', data: readFileSync(file).toString('base64') } };
    const ai = new Gemini({ key: readKey() });
    const [first, second] = await Promise.all([
      ai.ask(
        'You copy exam papers exactly and answer them carefully. Output only JSON.',
        [pdf, { text: 'Copy every multiple-choice question of this paper in English, in order, word for word. If a question depends on a passage, table or statement list, include that whole text in "question". Use \\n between statements and list items, plain text formulas, no markdown. JSON array: [{"n": question number, "question": "", "options": ["", "", "", ""], "answer": 1-4 (position of the right option, worked out by you; 0 if none is right or you are unsure), "why": "one or two short sentences: why it is right", "needsFigure": true only if it cannot be solved without a drawing}]' }],
      ),
      ai.ask(
        'You solve exam papers. Work out each answer carefully and independently. Output only JSON.',
        [pdf, { text: 'Solve every multiple-choice question of this paper. JSON array: [{"n": question number, "answer": 1-4 (position of the right option; 0 if none is right or you are unsure)}]' }],
      ),
    ]);
    const { kept, dropped } = mergeAnswers(parseJson(first), parseJson(second));
    writeFileSync(out, JSON.stringify({ paperId, title, examId, model: ai.used, dropped, questions: kept }, null, 1));
  }
  const p = JSON.parse(readFileSync(out, 'utf8'));
  console.log(`${paperId}: ${p.questions.length} kept, ${p.dropped.length} left out (${p.dropped.slice(0, 6).join('; ')})`);
  if (p.questions.length < 30) throw new Error('too few questions, not published');
  const store = new RestStore({ projectId: defaultProjectId(join(repo, '.firebaserc')) });
  await store.saveDoc('questionSets', `pyq--${paperId}`, {
    examId, subjectId: 'previous-papers', topicId: paperId, language: 'en', title: { en: p.title },
    questions: p.questions, questionCount: p.questions.length, premium: false, published: true, aiGenerated: true, model: p.model, runId: 'papers',
  });
  console.log(`LIVE pyq--${paperId}`);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  main(process.argv.slice(2)).catch((e) => {
    console.error(`ERROR ${e.message}`);
    process.exitCode = 1;
  });
}
