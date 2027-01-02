// Gemini (free) solves every question of the retyped papers once more, and writes the missing explanations.
// With --wait it tries again every hour when the free limit is used up.
//   node src/retype_why.mjs [name part] [--wait]   only questions without explanation; results: content/retyped/why/<paper>.json {n: {a, why}}
import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { Gemini, MODELS, OutOfQuota, readKey } from './lessons.js';
import { parseJson } from './papers.js';

const DIR = new URL('../../content/retyped/', import.meta.url);
mkdirSync(new URL('why/', DIR), { recursive: true });
const ai = new Gemini({ key: readKey() });
const papers = readdirSync(DIR).filter((f) => f.endsWith('.json') && f !== 'fixes.json' && f.includes(process.argv.slice(2).find((a) => !a.startsWith('--')) ?? '')).map((f) => ({ f, p: JSON.parse(readFileSync(new URL(f, DIR), 'utf8')) }))
  .sort((a, b) => Number(!!a.p.questions[0].explanation) - Number(!!b.p.questions[0].explanation));
const jobs = [];
for (const { f, p } of papers) {
  const file = new URL(`why/${f}`, DIR);
  const have = existsSync(file) ? JSON.parse(readFileSync(file, 'utf8')) : {};
  const todo = p.questions.filter((q) => !q.explanation && !have[q.id]);
  for (let i = 0; i < todo.length; i += 130) jobs.push({ f, file, list: todo.slice(i, i + 130) });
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
for (let i = 0, tries = 0; i < jobs.length;) {
  try {
    await run(jobs[i]);
    i++;
    tries = 0;
  } catch (e) {
    console.log(`${new Date().toLocaleString()} ${jobs[i].f}: ${e.message}`);
    if (!(e instanceof OutOfQuota)) {
      if (++tries > 2) { i++; tries = 0; }
      continue;
    }
    if (!process.argv.includes('--wait')) break;
    await new Promise((r) => setTimeout(r, 3600000));
    ai.models = [...MODELS];
  }
}
console.log('DONE');
