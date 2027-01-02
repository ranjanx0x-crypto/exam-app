// Writes full lessons with the owner's free Gemini key, one topic at a time.
//
//   node src/lessons.js check                 is a key saved, and does it work
//   node src/lessons.js write [--limit N] [--publish] [--wait] [--topic id] [--exam id]
//                                         --wait: when the free limit is empty, try again every hour
//   node src/lessons.js publish               publish finished drafts
// For lessons written by Claude while Gemini waits (neither takes the other's):
//   node src/lessons.js claim [--exam id]     reserve the last open lesson of the first unfinished exam, print it
//   node src/lessons.js add <key> <en.md> <or.md>    check, save and publish it
//   node src/lessons.js outline <file.json>   save chapter plans { topic key: [{en, or, covers}] }
//
// Exams are done one after another (EXAM_ORDER). First Gemini plans the chapters
// of each topic (content/lessons/auto/outlines.json): a narrow topic is one lesson,
// a broad one several. Each lesson takes 3 requests: English lesson, fact check, Odia lesson.
// Drafts stay in content/lessons/auto/, so a stopped run goes on where it was.
// Lessons the fact check rejects twice go to content/lessons/auto/<key>.review.txt.
// The key is read from GEMINI_API_KEY (Windows user setting); never print it.
import http from 'node:http';
import https from 'node:https';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

import { countPages } from './apply.js';
import { importOne } from './local.js';
import { defaultProjectId, RestStore } from './rest_store.js';
import { configFromEnv } from './run.js';

const repo = resolve(dirname(fileURLToPath(import.meta.url)), '..', '..');
const autoDir = join(repo, 'content', 'lessons', 'auto');

/** Each model has its own free daily limit; the next one is used when one is empty. */
export const MODELS = ['gemini-helium', 'gemini-4-hydrogen', 'gemini-3.8-flash'];
const PARKED = new Set(['school', 'entrance']);
/** Exams the owner wants now (docs: CLAUDE.md, owner rules). */
const EXAMS = ['opsc-', 'ossc-', 'osssc-', 'odisha-police-', 'odisha-civil-', 'ssc-', 'rrb-', 'ibps-', 'sbi-', 'rbi-'];

/** The owner wants one exam finished before the next. */
const EXAM_ORDER = ['opsc-', 'ossc-', 'osssc-', 'odisha-police-', 'odisha-civil-', 'ssc-combined-graduate', 'ssc-combined-higher', 'rrb-', 'ibps-', 'sbi-', 'rbi-'];
const MAX_CHAPTERS = 12;

export class OutOfQuota extends Error {}

export function readKey() {
  if (process.env.GEMINI_API_KEY) return process.env.GEMINI_API_KEY.trim();
  try {
    // A key saved after this program's parent started is only in the registry.
    const out = execFileSync('reg', ['query', 'HKCU\\Environment', '/v', 'GEMINI_API_KEY'], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] });
    return out.match(/GEMINI_API_KEY\s+REG_\w+\s+(\S+)/)?.[1] ?? '';
  } catch {
    return '';
  }
}

/** Joins the pieces of a streamed answer. */
export function readStream(raw) {
  let text = '';
  let reason;
  for (const line of raw.split(/\r?\n/)) {
    if (!line.startsWith('data:')) continue;
    const c = JSON.parse(line.slice(5)).candidates?.[0];
    text += (c?.content?.parts ?? []).filter((p) => !p.thought).map((p) => p.text ?? '').join('');
    reason = c?.finishReason ?? reason;
  }
  return { text, reason };
}

/**
 * Like fetch, but waits for a silent server. Node's fetch gives up after five
 * minutes without data, which is shorter than Gemini thinks about a whole paper.
 */
export function patientFetch(url, { method = 'GET', headers = {}, body, signal } = {}) {
  return new Promise((done, fail) => {
    const { request } = url.startsWith('http:') ? http : https;
    const req = request(url, { method, headers, signal }, (res) => {
      const parts = [];
      res.on('data', (d) => parts.push(d));
      res.on('error', fail);
      res.on('end', () => done({
        ok: res.statusCode >= 200 && res.statusCode < 300,
        status: res.statusCode,
        text: async () => Buffer.concat(parts).toString('utf8'),
      }));
    });
    req.on('error', fail);
    req.setSocketKeepAlive(true, 30000);
    req.end(body);
  });
}

export class Gemini {
  constructor({ key, fetchImpl = patientFetch, sleep = (ms) => new Promise((r) => setTimeout(r, ms)), models = MODELS }) {
    this.key = key;
    this.fetch = fetchImpl;
    this.sleep = sleep;
    this.models = [...models];
    this.used = null;
  }

  async ask(system, prompt) {
    let tries = 0;
    while (this.models.length > 0) {
      const model = this.models[0];
      let res;
      try {
        res = await this.fetch(`https://generativelanguage.googleapis.com/v1beta/models/${model}:streamGenerateContent?alt=sse`, {
          method: 'POST',
          headers: { 'Content-Type': 'application/json', 'x-goog-api-key': this.key },
          body: JSON.stringify({
            systemInstruction: { parts: [{ text: system }] },
            contents: [{ role: 'user', parts: typeof prompt === 'string' ? [{ text: prompt }] : prompt }],
            generationConfig: { maxOutputTokens: 65536 },
          }),
          signal: AbortSignal.timeout(1200000),
        });
      } catch (e) {
        if (++tries > 2) throw new Error(`no answer from Gemini: ${e.code ?? e.name}`);
        await this.sleep(10000);
        continue;
      }
      const raw = await res.text().catch(() => '');
      if (res.ok) {
        // Streamed, so a long answer never runs into a time limit.
        const { text, reason } = readStream(raw);
        if (reason !== 'STOP' || !text.trim()) throw new Error(`incomplete answer (${reason ?? 'empty'})`);
        this.used = model;
        return text.trim();
      }
      let body = {};
      try {
        body = [JSON.parse(raw)].flat()[0] ?? {};
      } catch {
        // not JSON: the status code is enough
      }
      const msg = String(body.error?.message ?? '');
      if (res.status === 401 || res.status === 403 || (res.status === 400 && /api key/i.test(msg))) {
        throw new Error(`Gemini refused the key (${res.status})`);
      }
      const daily = /PerDay/i.test(JSON.stringify(body.error?.details ?? ''));
      if ((res.status === 429 && (daily || tries >= 2)) || res.status === 404) {
        this.models.shift();
        tries = 0;
        continue;
      }
      if (res.status !== 429 && res.status < 500) throw new Error(`Gemini error ${res.status}: ${msg.slice(0, 200)}`);
      if (++tries > 3) {
        this.models.shift();
        tries = 0;
        continue;
      }
      await this.sleep(res.status === 429 ? 61000 : 15000);
    }
    throw new OutOfQuota('free limit used up for today');
  }
}

/** Only what the app's lesson view can show: no code marks or rules, one paragraph per plain line. */
export function tidy(text) {
  const out = [];
  let plain = false;
  for (const raw of text.replace(/\r/g, '').split('\n')) {
    if (/^\s*(```.*|-{3,}|\*{3,})\s*$/.test(raw)) continue;
    const line = raw.replace(/`/g, '').trimEnd();
    const isPlain = line.trim() !== '' && !/^\s*(#{1,4}\s|[-*]\s|\d+\.\s)/.test(line);
    if (isPlain && plain) out.push('');
    out.push(line);
    plain = isPlain;
  }
  return out.join('\n').replace(/\n{3,}/g, '\n\n').trim();
}

const clean = (t) => t.replace(/\r/g, '').replace(/^```(?:markdown)?\n([\s\S]*?)\n```$/, '$1').trim();

/** Returns the problem with a lesson, or null when it is fine. */
export function lessonProblem(text, lang) {
  const pages = text.split('\n').filter((l) => l.startsWith('# '));
  if (!text.startsWith('# ')) return 'must start with "# Page title"';
  if (pages.length < 6 || pages.length > 14) return `has ${pages.length} pages, needs 6 to 12`;
  const last = lang === 'en' ? /takeaway/i : /[\u0B00-\u0B7F]/;
  if (!last.test(pages.at(-1))) return 'last page must be the key takeaways';
  const words = text.split(/\s+/).length;
  if (words < (lang === 'en' ? 1400 : 900)) return `only ${words} words`;
  if (/<[a-z/][^>]*>|\]\(http|^\s*\|.*\|/im.test(text)) return 'has HTML, links or tables';
  if (/\$[^$\n]*\\|\\frac|\\times|\uFFFD/.test(text)) return 'has LaTeX or broken characters';
  if (lang === 'or') {
    const or = (text.match(/[\u0B00-\u0B7F]/g) ?? []).length;
    const other = (text.match(/[A-Za-z\u0900-\u097F]/g) ?? []).length;
    if (or < other * 3) return 'is not mostly in Odia script';
  }
  return null;
}

const teacher = (rules, sample) => `You are a patient teacher writing lessons for an exam app in Odisha, India. Follow these rules exactly:
${rules}
Never say what a named exam usually asks or how many questions it has, unless it is given to you. Write plain text formulas (for example 3/4 × 100), never LaTeX. For English-language topics, keep English example sentences in English. Output only the lesson.

A finished lesson that shows the wanted depth and style (another topic, do not copy it):
${sample}`;

const chapterText = (job) => (job.chapter
  ? `\nThis lesson is chapter ${job.chapter} of ${job.outline.length} of this topic, like a chapter of a textbook: "${job.outline[job.chapter - 1].en}".`
    + `\nTeach only this chapter, in full detail. It must cover: ${job.outline[job.chapter - 1].covers}`
    + `\nOther chapters, taught elsewhere: ${job.outline.filter((_, i) => i !== job.chapter - 1).map((c) => c.en).join('; ')}`
  : '');

/** Checks a chapter plan: { topic key: [{ en, or, covers }] } for every asked key. */
export function readOutlines(text, keys) {
  const all = JSON.parse(text.slice(text.indexOf('{'), text.lastIndexOf('}') + 1));
  const out = {};
  for (const key of keys) {
    const list = all[key];
    const good = Array.isArray(list) && list.length >= 1 && list.length <= MAX_CHAPTERS
      && list.every((c) => ['en', 'or', 'covers'].every((k) => typeof c?.[k] === 'string' && c[k].trim()) && c.en.length <= 150 && c.or.length <= 150 && /[\u0B00-\u0B7F]/.test(c.or));
    if (good) out[key] = list.map((c) => ({ en: c.en.trim(), or: c.or.trim(), covers: c.covers.trim() }));
  }
  return out;
}

async function planChapters(ai, jobs) {
  const text = await ai.ask(
    'You plan textbooks for Indian government job exams. Output only JSON.',
    `Plan the chapters for a complete textbook. Together the chapters of a topic must cover its ENTIRE syllabus for the exams named, in the depth those exams need, for a student who starts from zero. Each chapter becomes one lesson of about 3,000 to 4,500 words. A narrow topic (for example Coding-Decoding) is 1 chapter; a broad one (for example Indian History) up to ${MAX_CHAPTERS}. No revision, test or introduction-only chapters, no overlap between chapters, nothing that depends on this year's news.

JSON object: {"<topic key>": [{"en": "short chapter title", "or": "the title in Odia script", "covers": "every subtopic this chapter must teach, separated by commas"}]}

Topics:
${jobs.map((j) => `${j.key} | ${j.topic} | subject: ${j.subject} | exams: ${j.exams.join(', ')}`).join('\n')}`,
  );
  return readOutlines(text, jobs.map((j) => j.key));
}

/** One job per chapter; a topic with one chapter stays one job. */
export function chapterJobs(job, outline) {
  if (!outline || outline.length < 2) return [job];
  return outline.map((c, i) => ({ ...job, key: `${job.key}--c${i + 1}`, parent: job.key, chapter: i + 1, outline }));
}

/** Writes one topic. Returns { en, or, model } or throws. */
export async function writeLesson(ai, job, { rules, sampleEn, sampleOr }) {
  const what = `Topic: ${job.topic}\nSubject: ${job.subject}\nExams: ${job.exams.join(', ')}${chapterText(job)}`;
  const draft = async (system, prompt, lang) => {
    let problem = '';
    for (let i = 0; i < 2; i++) {
      const text = clean(await ai.ask(system, problem ? `${prompt}\n\nYour last try was rejected: it ${problem}. Write the full lesson again.` : prompt));
      problem = lessonProblem(text, lang);
      if (!problem) return text;
    }
    throw new Error(`${lang} lesson ${problem}`);
  };
  const enSystem = teacher(rules, sampleEn);
  let en = await draft(enSystem, `${what}\n\nWrite the full lesson in simple English.`, 'en');
  const model = ai.used;
  const check = () => ai.ask(
    'You check lessons for mistakes. Work out every calculation again and check every fact, date, name and rule. Ignore style.',
    `${what}\n\n${en}\n\nIf nothing is wrong, answer exactly OK. Otherwise list only the definite mistakes, each with the correction.`,
  );
  let verdict = await check();
  if (!/^OK\b/.test(verdict)) {
    en = await draft(enSystem, `${what}\n\nCorrect this lesson. Fix only these mistakes and keep the rest:\n${verdict}\n\nLesson:\n${en}`, 'en');
    verdict = await check();
    if (!/^OK\b/.test(verdict)) throw Object.assign(new Error('fact check still finds mistakes'), { review: `${verdict}\n\n${en}` });
  }
  const or = await draft(
    teacher(rules, sampleOr),
    `${what}\n\nWrite this lesson in natural, simple Odia (Odia script, not Hindi, not word for word). Keep the same pages in the same order, all examples, and digits 0-9. The last page is "# ମୁଖ୍ୟ କଥା".\n\n${en}`,
    'or',
  );
  const n = (t) => t.split('\n').filter((l) => l.startsWith('# ')).length;
  if (n(en) !== n(or)) throw new Error('Odia lesson has a different number of pages');
  return { en, or, model };
}

/** One job per topic id and name; exams that share a topic share the lesson. */
export function groupJobs(exams) {
  const jobs = new Map();
  for (const { exam, subjects } of exams) {
    for (const s of subjects) {
      for (const t of s.topics ?? []) {
        if (/current affairs/i.test(t.name?.en ?? '')) continue; // needs dated facts
        const key = t.id;
        const job = jobs.get(key) ?? { key, topic: t.name.en, topicOr: t.name.or ?? t.name.en, subject: s.name.en, exams: [], targets: [] };
        if (job.topic.toLowerCase() !== t.name.en.toLowerCase()) {
          const k2 = `${t.id}--${exam.id}`.slice(0, 120);
          jobs.set(k2, { key: k2, topic: t.name.en, topicOr: t.name.or ?? t.name.en, subject: s.name.en, exams: [exam.name.en], targets: [{ examId: exam.id, subjectId: s.id, topicId: t.id }] });
          continue;
        }
        if (!job.exams.includes(exam.name.en)) job.exams.push(exam.name.en);
        job.targets.push({ examId: exam.id, subjectId: s.id, topicId: t.id });
        jobs.set(key, job);
      }
    }
  }
  // Lessons that serve the most exams first.
  return [...jobs.values()].sort((a, b) => b.targets.length - a.targets.length);
}

async function loadJobs(store) {
  const file = join(autoDir, 'jobs.json'); // cached: saves database reads
  if (existsSync(file)) return JSON.parse(readFileSync(file, 'utf8'));
  const list = (await store.listExams()).filter((e) => EXAMS.some((p) => e.id.startsWith(p)) && !PARKED.has(e.category));
  const exams = [];
  for (const exam of list) exams.push({ exam, subjects: await store.listSubjects(exam.id) });
  const jobs = groupJobs(exams).filter((j) => j.key !== 'percentage');
  writeFileSync(file, JSON.stringify(jobs, null, 1));
  return jobs;
}

/** [ready] (chapters only): the numbers of the finished chapters, listed on chapter 1; [pages]: all their pages together. */
export async function publishLesson(store, cfg, job, lesson, ready = [], pages = undefined) {
  const meta = { aiGenerated: true, model: lesson.model, runId: `lessons-${new Date().toISOString().slice(0, 10)}` };
  for (const t of job.targets) {
    const c = job.outline?.[job.chapter - 1];
    const extra = c ? { chapter: job.chapter } : {};
    if (pages) extra.lessonPages = pages;
    if (job.chapter === 1) extra.chapters = ready.map((n) => ({ n, title_en: job.outline[n - 1].en, title_or: job.outline[n - 1].or }));
    await importOne(store, cfg, { kind: 'notes', ...t, ...extra, title_en: c?.en ?? job.topic, title_or: c?.or ?? job.topicOr, body_en: tidy(lesson.en), body_or: tidy(lesson.or) }, meta);
  }
}

async function main(argv) {
  const cmd = argv[0];
  const opt = (name) => (argv.includes(name) ? argv[argv.indexOf(name) + 1] : undefined);
  mkdirSync(autoDir, { recursive: true });
  const key = readKey();
  if (['write', 'check'].includes(cmd) && !key) {
    console.log('NO KEY: GEMINI_API_KEY is not saved on this PC yet.');
    process.exitCode = 2;
    return;
  }
  const ai = new Gemini({ key });
  if (cmd === 'check') {
    await ai.ask('Answer in one word.', 'Say OK.');
    console.log(`Key works (${ai.used}).`);
    return;
  }
  if (!['write', 'publish', 'claim', 'add', 'outline'].includes(cmd)) throw new Error('use: check | write | publish | claim | add | outline');
  const store = new RestStore({ projectId: defaultProjectId(join(repo, '.firebaserc')) });
  const cfg = configFromEnv();
  const path = (job, ext) => join(autoDir, `${job.key}.${ext}`);
  const jobs = (await loadJobs(store)).filter(
    (j) => (!opt('--topic') || j.key === opt('--topic')) && (!opt('--exam') || j.targets.some((t) => t.examId.startsWith(opt('--exam')))),
  );
  const outlineFile = join(autoDir, 'outlines.json');
  const outlines = existsSync(outlineFile) ? JSON.parse(readFileSync(outlineFile, 'utf8')) : {};
  const has = (job, ext) => existsSync(path(job, ext));
  const expand = (list) => list.flatMap((j) => chapterJobs(j, outlines[j.key]));
  const save = (job, lesson) => writeFileSync(path(job, 'json'), JSON.stringify(lesson, null, 1));
  const publish = async (job) => {
    const saved = JSON.parse(readFileSync(path(job, 'json'), 'utf8'));
    if (saved.published) return;
    if (!job.chapter) {
      await publishLesson(store, cfg, job, saved);
    } else {
      // Chapter 1 is what the app opens and lists the others, so it goes last.
      const all = chapterJobs({ ...job, key: job.parent }, job.outline);
      if (!has(all[0], 'json')) return;
      if (job.chapter > 1) await publishLesson(store, cfg, job, saved);
      const ready = all.filter((c) => has(c, 'json') && (c.chapter === 1 || c.chapter === job.chapter || JSON.parse(readFileSync(path(c, 'json'), 'utf8')).published)).map((c) => c.chapter);
      const read = (n) => JSON.parse(readFileSync(path(all[n - 1], 'json'), 'utf8'));
      const pages = ready.reduce((sum, n) => sum + countPages(tidy(read(n).en)), 0);
      await publishLesson(store, cfg, all[0], read(1), ready, pages);
    }
    save(job, { ...saved, published: true });
    console.log(`LIVE ${job.key} (${job.targets.length} exams)`);
  };
  const publishAll = async () => {
    for (const job of expand(jobs)) if (has(job, 'json')) await publish(job);
  };
  if (cmd === 'publish') return publishAll();
  if (cmd === 'outline') {
    const got = readOutlines(readFileSync(argv[1], 'utf8'), jobs.map((j) => j.key).filter((k) => !outlines[k]));
    writeFileSync(outlineFile, JSON.stringify({ ...outlines, ...got }, null, 1));
    console.log(`saved plans for ${Object.keys(got).length} topics`);
    return;
  }
  if (cmd === 'add') {
    const job = expand(jobs).find((j) => j.key === argv[1]);
    if (!job) throw new Error(`no lesson ${argv[1]}`);
    if (has(job, 'json')) throw new Error(`${job.key} is already written`);
    const [en, or] = [argv[2], argv[3]].map((f) => clean(readFileSync(f, 'utf8').replace(/\r/g, '')));
    const problem = lessonProblem(en, 'en') ?? lessonProblem(or, 'or');
    if (problem) throw new Error(`lesson ${problem}`);
    save(job, { en, or, model: 'claude' });
    return publish(job);
  }
  // Also picks up lessons whose publishing failed in an earlier run.
  if (argv.includes('--publish')) await publishAll();
  const prompt = readFileSync(join(repo, 'content', 'PROMPT.md'), 'utf8').replace(/\r/g, '');
  const read = (l) => readFileSync(join(repo, 'content', 'lessons', `percentage.${l}.md`), 'utf8').replace(/\r/g, '');
  const parts = { rules: prompt.split('## Study notes quality (strict)')[1].split('\n## ')[0].trim(), sampleEn: read('en'), sampleOr: read('or') };
  const examJobs = EXAM_ORDER.map((id) => jobs.filter((j) => j.targets.some((t) => t.examId.startsWith(id))));
  // Reserved by the other writer in the last 3 hours.
  const claimed = (j) => has(j, 'claim') && Date.now() - Date.parse(readFileSync(path(j, 'claim'), 'utf8')) < 3 * 3600000;
  const unwritten = (list) => expand(list).filter((j) => !has(j, 'json') && !has(j, 'review.txt') && !claimed(j));
  const unplanned = (list) => list.filter((j) => !outlines[j.key] && !has(j, 'json'));
  const failed = new Map(); // a lesson or plan gets 3 tries in one run
  const canTry = (key) => (failed.get(key) ?? 0) < 3;
  if (cmd === 'claim') {
    for (const list of examJobs) {
      const bare = unplanned(list);
      if (bare.length > 0) {
        console.log(`PLAN FIRST (outline command):\n${bare.map((j) => `${j.key} | ${j.topic} | ${j.subject} | ${j.exams.join(', ')}`).join('\n')}`);
        return;
      }
      const job = unwritten(list).at(-1); // Gemini works from the start of the list
      if (!job) continue;
      writeFileSync(path(job, 'claim'), new Date().toISOString());
      console.log(JSON.stringify({ key: job.key, topic: job.topic, subject: job.subject, exams: job.exams, chapter: job.chapter, outline: job.outline }, null, 1));
      return;
    }
    console.log('NOTHING LEFT');
    return;
  }
  /** The next piece of work: the first exam that still has any. */
  const next = () => {
    for (const list of examJobs) {
      const plan = unplanned(list).filter((j) => canTry(`plan ${j.key}`)).slice(0, 14);
      if (plan.length > 0) return { plan };
      const job = unwritten(list.filter((j) => !unplanned([j]).length)).find((j) => canTry(j.key));
      if (job) return { job };
    }
    return null;
  };
  const progress = () => EXAM_ORDER.map((id, i) => `${id}: ${expand(examJobs[i]).filter((j) => has(j, 'json')).length}/${expand(examJobs[i]).length}`).join('  ');
  console.log(progress());
  let left = Number(opt('--limit') ?? 100000);
  let fails = 0;
  const pause = async (why) => {
    console.log(`WAIT ${new Date().toLocaleString()} ${why}; next try in 1 hour`);
    await ai.sleep(3600000);
    ai.models = [...MODELS];
    fails = 0;
  };
  for (;;) {
    const work = next();
    if (!work || left <= 0) break;
    const { plan, job } = work;
    try {
      if (plan) {
        const got = await planChapters(ai, plan);
        // Plans saved by Claude meanwhile win.
        Object.assign(outlines, got, existsSync(outlineFile) ? JSON.parse(readFileSync(outlineFile, 'utf8')) : {});
        writeFileSync(outlineFile, JSON.stringify(outlines, null, 1));
        for (const j of plan) if (!got[j.key]) failed.set(`plan ${j.key}`, (failed.get(`plan ${j.key}`) ?? 0) + 1);
        console.log(`PLAN ${Object.keys(got).length} of ${plan.length} topics: ${Object.values(got).flat().length} chapters`);
        fails = 0;
        continue;
      }
      if (!has(job, 'json')) writeFileSync(path(job, 'claim'), new Date().toISOString());
      const lesson = await writeLesson(ai, job, parts);
      if (has(job, 'json')) continue;
      save(job, lesson);
      console.log(`OK   ${job.key}   ${progress().split('  ').find((p) => !/: (\d+)\/\1$/.test(p)) ?? ''}`);
      left--;
      fails = 0;
      if (argv.includes('--publish')) {
        await publish(job).catch((e) => console.log(`NOT LIVE YET ${job.key}: ${e.message}`));
      }
    } catch (e) {
      const wait = argv.includes('--wait');
      if (e instanceof OutOfQuota) {
        if (wait) {
          await pause(e.message);
          continue;
        }
        console.log(`STOP ${e.message}`);
        return;
      }
      if (e.review) writeFileSync(path(job, 'review.txt'), e.review);
      const names = plan ? plan.map((j) => `plan ${j.key}`) : [job.key];
      console.log(`FAIL ${plan ? 'chapter plan' : job.key}: ${e.message}`);
      if (/refused the key/.test(e.message)) return;
      for (const n of names) failed.set(n, (failed.get(n) ?? 0) + 1);
      if (++fails >= 4) {
        if (!wait) return;
        await pause('4 failures in a row');
      }
    }
  }
  if (argv.includes('--publish')) await publishAll();
  console.log(`DONE ${progress()}`);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  main(process.argv.slice(2)).catch((e) => {
    console.error(`ERROR ${e.message}`);
    process.exitCode = 1;
  });
}
