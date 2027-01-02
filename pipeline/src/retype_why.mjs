// Gemini (free) solves every question of the retyped papers once more, and writes the missing explanations.
//   node src/retype_why.mjs [name part]   results: content/retyped/why/<paper>.json {n: {a, why}}
import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { Gemini, OutOfQuota, readKey } from './lessons.js';
import { parseJson } from './papers.js';

const DIR = new URL('../../content/retyped/', import.meta.url);
mkdirSync(new URL('why/', DIR), { recursive: true });
const ai = new Gemini({ key: readKey() });
const papers = readdirSync(DIR).filter((f) => f.endsWith('.json') && f !== 'fixes.json' && f.includes(process.argv[2] ?? '')).map((f) => ({ f, p: JSON.parse(readFileSync(new URL(f, DIR), 'utf8')) }))
  .sort((a, b) => Number(!!a.p.questions[0].explanation) - Number(!!b.p.questions[0].explanation));
const jobs = [];
for (const { f, p } of papers) {
  const file = new URL(`why/${f}`, DIR);
  const have = existsSync(file) ? JSON.parse(readFileSync(file, 'utf8')) : {};
  const todo = p.questions.filter((q) => !have[q.id]);
  for (let i = 0; i < todo.length; i += 100) jobs.push({ f, file, list: todo.slice(i, i + 100) });
}
console.log(`${jobs.length} requests`);
async function run(job) {
  const text = job.list.map((q) => `[${q.id}] ${q.text}\n${q.options.map((o, i) => `${i + 1}) ${o}`).join('\n')}`).join('\n\n');
  const got = parseJson(await ai.ask('You solve exam questions carefully and explain them to a beginner. Output only JSON.',
    `Solve each question. JSON array: [{"id": "q1", "a": 1-4 (position of the right option; 0 if none is right, two are right, or the text is broken), "why": "one or two short sentences (at most 35 words) saying why that option is right; for sums show the working; in Odia if the question is in Odia, else in English; do not mention option numbers"}]\n\n${text}`));
  const have = existsSync(job.file) ? JSON.parse(readFileSync(job.file, 'utf8')) : {};
  for (const g of got) if (job.list.some((q) => q.id === g.id)) have[g.id] = { a: g.a, why: String(g.why ?? '').trim() };
  writeFileSync(job.file, JSON.stringify(have, null, 1));
  console.log(`${job.f} +${got.length} (${ai.used})`);
}
// Jobs of one paper write the same file, so each paper is done in order; three papers at a time.
const queue = Object.values(Object.groupBy(jobs, (j) => j.f));
let stop = false;
await Promise.all([1, 2, 3].map(async () => {
  for (let list; !stop && (list = queue.shift());) for (const job of list) {
    try { if (!stop) await run(job); } catch (e) {
      console.log(`FAIL ${job.f}: ${e.message}`);
      if (e instanceof OutOfQuota) stop = true;
    }
  }
}));
console.log('DONE');
