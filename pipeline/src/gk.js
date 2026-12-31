// GK & Current Affairs: one doc per day (gkDaily/{date}) with its quiz as two
// normal question sets, and the chapters of the Odisha GK book (gkLibrary).
import { isValidId, localized, shuffleOptions, validateQuestion } from './validate.js';

export const AREAS = ['odisha', 'india', 'world', 'economy', 'science', 'sports', 'awards'];
const DAY = /^\d{4}-\d{2}-\d{2}$/;
const ODIA = /[\u0B00-\u0B7F]/;

/** English + Odia are both required: the app must never show a half-translated day. */
function both(item, key, ctx, max) {
  const t = localized(item?.[key], item?.[`${key}_or`]);
  if (!t.or || !ODIA.test(t.or)) throw new Error(`${ctx}.${key}_or must be Odia`);
  for (const v of Object.values(t)) {
    if (v.length > max) throw new Error(`${ctx}.${key} is over ${max} characters`);
    if (v.includes('\uFFFD')) throw new Error(`${ctx}.${key} has broken characters`);
  }
  return t;
}

function list(v, name, min, max) {
  if (!Array.isArray(v) || v.length < min || v.length > max) throw new Error(`${name}: ${min}-${max} items`);
  return v;
}

export async function applyGkDaily(store, doc, meta, { today }) {
  const { date } = doc;
  if (!DAY.test(date ?? '') || Number.isNaN(Date.parse(date))) throw new Error('date must be YYYY-MM-DD');
  // The PC runs in India (UTC+5:30), `today` is UTC: allow one day ahead.
  if (Date.parse(date) > Date.parse(today) + 86400000) throw new Error('date is in the future');
  const news = list(doc.news, 'news', 5, 15).map((n, i) => {
    const ctx = `news[${i}]`;
    if (!AREAS.includes(n.area)) throw new Error(`${ctx}.area must be one of ${AREAS.join('/')}`);
    if (typeof n.source !== 'string' || !n.source.trim() || n.source.length > 80) throw new Error(`${ctx}.source required`);
    if (!/^https:\/\/[^\s]+$/.test(n.sourceUrl ?? '')) throw new Error(`${ctx}.sourceUrl must be an https link`);
    return { area: n.area, title: both(n, 'title', ctx, 200), text: both(n, 'text', ctx, 1200), source: n.source.trim(), sourceUrl: n.sourceUrl };
  });
  if (!news.some((n) => n.area === 'odisha')) throw new Error('news needs at least one odisha item');
  const facts = list(doc.facts, 'facts', 3, 10).map((f, i) => ({
    title: both(f, 'title', `facts[${i}]`, 200),
    text: both(f, 'text', `facts[${i}]`, 1200),
  }));
  const quiz = list(doc.quiz, 'quiz', 10, 15);
  const build = (or) =>
    quiz.map((q, i) => {
      const ctx = `quiz[${i}]`;
      both(q, 'text', ctx, 500);
      both(q, 'explanation', ctx, 800);
      if (!Array.isArray(q.options) || q.options.length !== 4) throw new Error(`${ctx}.options: 4 items`);
      if (!Array.isArray(q.options_or) || q.options_or.length !== 4) throw new Error(`${ctx}.options_or: 4 items`);
      // Same order in both languages: shuffled by the English text.
      const order = shuffleOptions(q.text, ['0', '1', '2', '3'], q.correctIndex);
      const src = or ? q.options_or : q.options;
      return validateQuestion({
        id: `q${i + 1}`,
        text: or ? q.text_or : q.text,
        options: order.options.map((k) => src[Number(k)]),
        correctIndex: order.correctIndex,
        explanation: or ? q.explanation_or : q.explanation,
      });
    });
  const sets = { en: build(false), or: build(true) };
  const ids = {};
  for (const lang of ['en', 'or']) {
    ids[lang] = `daily-gk--${date}--${lang}`;
    await store.saveDoc('questionSets', ids[lang], {
      examId: 'daily-gk',
      subjectId: 'current-affairs',
      topicId: date,
      title: { en: `Daily GK quiz · ${date}`, or: `ଦୈନିକ ଜିକେ କୁଇଜ୍ · ${date}` },
      language: lang,
      version: 1,
      premium: false,
      published: true,
      questions: sets[lang],
      ...meta,
    });
  }
  await store.saveDoc('gkDaily', date, { date, published: true, news, facts, quiz: ids, ...meta });
  return { id: date, news: news.length, facts: facts.length, questions: quiz.length };
}

export async function applyGkChapter(store, doc, meta) {
  if (!isValidId(doc.id)) throw new Error('id invalid');
  if (!Number.isInteger(doc.order) || doc.order < 1) throw new Error('order must be 1 or more');
  const title = both(doc, 'title', 'chapter', 120);
  const body = both(doc, 'body', 'chapter', 60000);
  const count = (s) => (s.match(/^# /gm) ?? []).length;
  const pages = count(body.en);
  if (pages < 4 || pages > 14) throw new Error('body needs 4-14 pages');
  if (count(body.or) !== pages) throw new Error(`Odia has ${count(body.or)} pages, English ${pages}`);
  await store.saveDoc('gkLibrary', doc.id, { order: doc.order, title, body, published: true, ...meta });
  return { id: doc.id, pages };
}
