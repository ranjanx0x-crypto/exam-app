// Turns generated content (from the Claude API pipeline OR from Claude Code
// writing JSON files) into validated Firestore writes. One code path for both,
// so the same rules apply everywhere.
import { localized, questionKey, slugify, validateQuestion } from './validate.js';

export const CATEGORY_ORDER = ['odisha_state', 'central_govt', 'entrance', 'school_board'];

/**
 * @param {any} store
 * @param {{ category: string, exams: Array<{name_en,name_or,description_en,description_or,conducting_body}> }} input
 * @param {object} meta  aiGenerated/model/runId tags
 * @returns {Promise<string[]>} created exam ids
 */
export async function applyExamList(store, { category, exams }, meta) {
  const ci = CATEGORY_ORDER.indexOf(category);
  if (ci < 0) throw new Error(`unknown category ${category}`);
  const existing = await store.listExams();
  const taken = new Set(existing.map((e) => e.id));
  const haveNames = new Set(existing.map((e) => (e.name?.en ?? '').toLowerCase()));
  const inCategory = existing.filter((e) => e.category === category).length;
  const created = [];
  for (const x of exams) {
    if (haveNames.has(String(x.name_en).trim().toLowerCase())) continue;
    const id = slugify(x.name_en, taken, 'exam');
    taken.add(id);
    haveNames.add(String(x.name_en).trim().toLowerCase());
    await store.createExam(id, {
      name: localized(x.name_en, x.name_or),
      description: localized(x.description_en, x.description_or),
      conductingBody: String(x.conducting_body ?? ''),
      category,
      order: (ci + 1) * 100 + inCategory + created.length,
      published: false, // published once its syllabus exists
      ...meta,
    });
    created.push(id);
  }
  return created;
}

/**
 * @param {{ subjects: Array<{name_en,name_or,topics:Array<{name_en,name_or}>}>, sources?: string[], officialSourceFound?: boolean }} input
 * @returns {Promise<number>} subjects written
 */
export async function applySyllabus(store, exam, input, cfg, meta) {
  if ((await store.listSubjects(exam.id)).length > 0) throw new Error(`${exam.id} already has a syllabus`);
  const subjectIds = new Set();
  const subjects = input.subjects.slice(0, cfg.maxSubjects).map((s, i) => {
    const id = slugify(s.name_en, subjectIds, 'subject');
    subjectIds.add(id);
    const topicIds = new Set();
    return {
      id,
      name: localized(s.name_en, s.name_or),
      order: i + 1,
      topics: (s.topics ?? []).slice(0, cfg.maxTopicsPerSubject).map((t) => {
        const tid = slugify(t.name_en, topicIds, 'topic');
        topicIds.add(tid);
        return { id: tid, name: localized(t.name_en, t.name_or), sets: [] };
      }),
      sources: (input.sources ?? []).filter((u) => /^https?:\/\//.test(u)).slice(0, 10),
      officialSourceFound: input.officialSourceFound === true,
      ...meta,
    };
  });
  if (subjects.length === 0 || subjects.every((s) => s.topics.length === 0)) {
    throw new Error('no subjects/topics');
  }
  await store.saveSubjects(exam.id, subjects);
  if (!exam.published && exam.aiGenerated) await store.setExamPublished(exam.id, true);
  return subjects.length;
}

/** Number of existing sets for a topic in a language (from the summary ids). */
export function setCount(topic, lang) {
  return (topic.sets ?? []).filter((s) => s.id.includes(`--${lang}-`)).length;
}

/**
 * Validates, de-duplicates and publishes one question set.
 * Questions may use `correct_index` or `correctIndex`; `confident: false` drops one.
 * @returns {Promise<{ id: string, kept: number, dropped: number }>}
 */
export async function applyQuestionSet(store, { exam, subject, topic, lang, questions }, cfg, meta) {
  const existing = await store.listSetsForTopic(exam.id, subject.id, topic.id);
  const seen = new Set(existing.flatMap((s) => (s.questions ?? []).map((q) => questionKey(q.text))));
  const kept = [];
  let dropped = 0;
  for (const q of questions) {
    try {
      if (q.confident === false) throw new Error('not confident');
      const v = validateQuestion({
        id: `q${kept.length + 1}`,
        text: q.text,
        options: q.options,
        correctIndex: q.correct_index ?? q.correctIndex,
        explanation: q.explanation,
      });
      const key = questionKey(v.text);
      if (seen.has(key)) throw new Error('duplicate');
      seen.add(key);
      kept.push(v);
    } catch {
      dropped++;
    }
  }
  if (kept.length < cfg.minQuestionsPerSet) {
    throw new Error(`only ${kept.length} usable questions (${dropped} dropped)`);
  }
  const n = existing.filter((s) => s.language === lang).length + 1;
  const id = `${exam.id}--${topic.id}--${lang}-${n}`.slice(0, 120);
  const title = {
    en: `${topic.name.en} · Practice ${n}`,
    ...(topic.name.or ? { or: `${topic.name.or} · ଅଭ୍ୟାସ ${n}` } : {}),
  };
  await store.publishSet(
    {
      id,
      examId: exam.id,
      subjectId: subject.id,
      topicId: topic.id,
      title,
      language: lang,
      version: 1,
      premium: false,
      published: true,
      questions: kept,
      ...meta,
    },
    { id, title, questionCount: kept.length, premium: false },
  );
  return { id, kept: kept.length, dropped };
}

/** Next work, fewest-first: what Claude (API or Code) should generate. */
export async function nextWork(store, cfg) {
  const exams = await store.listExams();
  const byCategory = Object.fromEntries(
    CATEGORY_ORDER.map((c) => [c, exams.filter((e) => e.category === c).map((e) => e.name?.en ?? e.id)]),
  );
  const examsNeeded = CATEGORY_ORDER.filter((c) => byCategory[c].length < cfg.examsPerCategory).map((c) => ({
    category: c,
    have: byCategory[c],
    add: cfg.examsPerCategory - byCategory[c].length,
  }));
  const syllabusNeeded = [];
  const slots = [];
  for (const exam of exams) {
    const subjects = await store.listSubjects(exam.id);
    if (subjects.length === 0) {
      syllabusNeeded.push({ examId: exam.id, name: exam.name?.en ?? exam.id, conductingBody: exam.conductingBody ?? '' });
      continue;
    }
    for (const subject of subjects) {
      for (const topic of subject.topics ?? []) {
        for (const lang of cfg.languages) {
          const count = setCount(topic, lang);
          if (count < cfg.maxSetsPerTopic) slots.push({ exam, subject, topic, lang, count });
        }
      }
    }
  }
  slots.sort((a, b) => a.count - b.count || (a.exam.order ?? 0) - (b.exam.order ?? 0));
  return { examsNeeded, syllabusNeeded, slots };
}

/** Id of the study-notes doc for one topic. Same rule in packages/core (noteId). */
export function noteId(examId, subjectId, topicId) {
  return `${examId}--${subjectId}--${topicId}`;
}

/**
 * Validates and publishes (or replaces) the study notes for one topic.
 * Every enabled language needs a title and a markdown body.
 * @param {{ title_en, title_or, body_en, body_or, read_minutes? }} doc
 * @returns {Promise<{ id: string, minutes: number }>}
 */
export async function applyNotes(store, { exam, subject, topic, doc }, cfg, meta) {
  const title = {};
  const body = {};
  for (const lang of cfg.languages) {
    const t = typeof doc[`title_${lang}`] === 'string' ? doc[`title_${lang}`].trim() : '';
    const b = typeof doc[`body_${lang}`] === 'string' ? doc[`body_${lang}`].trim() : '';
    if (!t) throw new Error(`title_${lang} required`);
    if (t.length > 200) throw new Error(`title_${lang} too long`);
    if (b.length < 300) throw new Error(`body_${lang} too short (min 300 chars)`);
    if (b.length > 20000) throw new Error(`body_${lang} too long (max 20000 chars)`);
    if (/<\s*script|javascript:/i.test(b)) throw new Error(`body_${lang} contains unsafe markup`);
    title[lang] = t;
    body[lang] = b;
  }
  const words = body.en.split(/\s+/).length;
  const given = doc.read_minutes ?? doc.readMinutes;
  const minutes = Number.isInteger(given) && given >= 1 && given <= 30 ? given : Math.min(30, Math.max(3, Math.round(words / 180)));
  const id = noteId(exam.id, subject.id, topic.id);
  await store.saveNote(id, {
    examId: exam.id,
    subjectId: subject.id,
    topicId: topic.id,
    title,
    body,
    languages: Object.keys(body),
    readMinutes: minutes,
    published: true,
    ...meta,
  });
  return { id, minutes };
}

/** Topics of published-syllabus exams that have no study notes yet, in exam/syllabus order. */
export async function notesNeeded(store) {
  const have = new Set(await store.listNoteIds());
  const exams = (await store.listExams()).sort((a, b) => (a.order ?? 0) - (b.order ?? 0));
  const out = [];
  for (const exam of exams) {
    const subjects = (await store.listSubjects(exam.id)).sort((a, b) => (a.order ?? 0) - (b.order ?? 0));
    for (const subject of subjects) {
      for (const topic of subject.topics ?? []) {
        if (have.has(noteId(exam.id, subject.id, topic.id))) continue;
        out.push({
          examId: exam.id,
          exam: exam.name?.en,
          subjectId: subject.id,
          subject: subject.name?.en,
          topicId: topic.id,
          topic: topic.name?.en,
          topicOr: topic.name?.or,
          hasQuestionSets: (topic.sets ?? []).length > 0,
        });
      }
    }
  }
  // Topics that already have practice sets first: the daily plan pairs notes with a test.
  return out.sort((a, b) => Number(b.hasQuestionSets) - Number(a.hasQuestionSets));
}
