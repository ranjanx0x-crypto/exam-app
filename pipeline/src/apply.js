// Turns generated content (from the Claude API pipeline OR from Claude Code
// writing JSON files) into validated Firestore writes. One code path for both,
// so the same rules apply everywhere.
import { DIFFICULTIES, localized, questionKey, shuffleOptions, slugify, validateQuestion } from './validate.js';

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

/**
 * Adds chapters (topics) to an exam that already has a syllabus, keeping every
 * existing topic and its sets. Subjects are matched by id (slug of name_en);
 * unknown subjects are appended. Topics whose slug already exists are skipped.
 * @param {{ subjects: Array<{name_en,name_or,topics:Array<{name_en,name_or}>}> }} input
 * @returns {Promise<{ added: number, subjects: number }>}
 */
export async function applyTopics(store, exam, input, cfg, meta) {
  const subjects = await store.listSubjects(exam.id);
  if (subjects.length === 0) throw new Error(`${exam.id} has no syllabus yet (send kind "syllabus" first)`);
  const maxTopics = cfg.maxTopicsPerBookSubject ?? 30;
  let added = 0;
  const touched = new Set();
  for (const s of input.subjects ?? []) {
    if (!s?.name_en) continue;
    const want = slugify(s.name_en, new Set(), 'subject');
    let subj = subjects.find((x) => x.id === want || x.name?.en?.toLowerCase() === s.name_en.toLowerCase());
    if (!subj) {
      if (subjects.length >= cfg.maxSubjects + 4) continue;
      subj = {
        id: slugify(s.name_en, new Set(subjects.map((x) => x.id)), 'subject'),
        name: localized(s.name_en, s.name_or),
        order: Math.max(0, ...subjects.map((x) => x.order ?? 0)) + 1,
        topics: [],
        sources: [],
        officialSourceFound: false,
        ...meta,
      };
      subjects.push(subj);
    }
    const ids = new Set((subj.topics ?? []).map((t) => t.id));
    for (const t of s.topics ?? []) {
      if (!t?.name_en || subj.topics.length >= maxTopics) continue;
      const tid = slugify(t.name_en, new Set(), 'topic');
      if (ids.has(tid)) continue;
      ids.add(tid);
      subj.topics.push({ id: tid, name: localized(t.name_en, t.name_or), sets: [] });
      added++;
      touched.add(subj.id);
    }
  }
  if (added > 0) await store.saveSubjects(exam.id, subjects.filter((x) => touched.has(x.id)));
  return { added, subjects: touched.size };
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
export async function applyQuestionSet(store, { exam, subject, topic, lang, questions, difficulty }, cfg, meta) {
  if (difficulty !== undefined && !DIFFICULTIES.includes(difficulty)) throw new Error(`bad difficulty ${difficulty}`);
  const existing = await store.listSetsForTopic(exam.id, subject.id, topic.id);
  const seen = new Set(existing.flatMap((s) => (s.questions ?? []).map((q) => questionKey(q.text))));
  const kept = [];
  let dropped = 0;
  for (const q of questions) {
    try {
      if (q.confident === false) throw new Error('not confident');
      const mixed = shuffleOptions(q.text, q.options, q.correct_index ?? q.correctIndex);
      const v = validateQuestion({
        id: `q${kept.length + 1}`,
        text: q.text,
        options: mixed.options,
        correctIndex: mixed.correctIndex,
        explanation: q.explanation,
        difficulty: q.difficulty ?? difficulty,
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
  // Set level = most common question difficulty (ties go to the harder one).
  const counts = DIFFICULTIES.map((d) => kept.filter((q) => q.difficulty === d).length);
  const level = DIFFICULTIES[counts.lastIndexOf(Math.max(...counts))];
  const levelName = { easy: ['Easy', 'ସହଜ'], medium: ['Medium', 'ମଧ୍ୟମ'], hard: ['Hard', 'କଠିନ'] }[level];
  const title = {
    en: `${topic.name.en} · Practice ${n} (${levelName[0]})`,
    ...(topic.name.or ? { or: `${topic.name.or} · ଅଭ୍ୟାସ ${n} (${levelName[1]})` } : {}),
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
      level,
      questions: kept,
      ...meta,
    },
    { id, title, questionCount: kept.length, premium: false, level },
  );
  return { id, kept: kept.length, dropped, level };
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

/** Pages of a full lesson ("# " lines); 0 for short notes, which have none. */
export const countPages = (markdown) => markdown.split('\n').filter((l) => l.startsWith('# ')).length;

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
    if (b.length > 60000) throw new Error(`body_${lang} too long (max 60000 chars)`);
    if (/<\s*script|javascript:/i.test(b)) throw new Error(`body_${lang} contains unsafe markup`);
    title[lang] = t;
    body[lang] = b;
  }
  const words = body.en.split(/\s+/).length;
  const given = doc.read_minutes ?? doc.readMinutes;
  const minutes = Number.isInteger(given) && given >= 1 && given <= 60 ? given : Math.min(60, Math.max(3, Math.round(words / 180)));
  // A broad topic has several chapters: c1 is the topic's own note and lists
  // them all, the others are saved beside it as <topic>--c2, <topic>--c3 ...
  const chapterNo = doc.chapter ?? 1;
  if (!Number.isInteger(chapterNo) || chapterNo < 1 || chapterNo > 20) throw new Error('chapter must be 1-20');
  const topicId = chapterNo === 1 ? topic.id : `${topic.id}--c${chapterNo}`;
  const chapters = (doc.chapters ?? []).map((c, i) => ({
    topicId: c.n === 1 ? topic.id : `${topic.id}--c${c.n}`,
    title: Object.fromEntries(cfg.languages.map((l) => {
      const t = String(c[`title_${l}`] ?? '').trim();
      if (!t || t.length > 200) throw new Error(`chapters[${i}].title_${l} required (<=200)`);
      return [l, t];
    })),
  }));
  const id = noteId(exam.id, subject.id, topicId);
  await store.saveNote(id, {
    examId: exam.id,
    subjectId: subject.id,
    topicId,
    ...(chapterNo === 1 && chapters.length > 1 ? { chapters } : {}),
    title,
    body,
    languages: Object.keys(body),
    readMinutes: minutes,
    published: true,
    ...meta,
  });
  // The topic list shows "Full lesson, N pages" without reading every note.
  if (chapterNo === 1 && store.setLessonPages) {
    const pages = Number.isInteger(doc.lessonPages) ? doc.lessonPages : countPages(body.en);
    await store.setLessonPages(exam.id, subject.id, topic.id, pages);
  }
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

const pair = (o, key, ctx, required = true) => {
  const en = typeof o?.[`${key}_en`] === 'string' ? o[`${key}_en`].trim() : '';
  const or = typeof o?.[`${key}_or`] === 'string' ? o[`${key}_or`].trim() : '';
  if (!en) {
    if (required) throw new Error(`${ctx}.${key}_en required`);
    return undefined;
  }
  if (/\uFFFD/.test(en + or)) throw new Error(`${ctx}.${key} has broken characters (U+FFFD)`);
  return or ? { en, or } : { en };
};
const int = (v, ctx, min, max) => {
  if (!Number.isInteger(v) || v < min || v > max) throw new Error(`${ctx} must be an integer ${min}..${max}`);
  return v;
};

/**
 * Validates and publishes (or replaces) the exam guide: eligibility, stages,
 * paper pattern, syllabus focus and the mock-test blueprint.
 * Mock sections may only draw from subjects in the exam's syllabus.
 */
export async function applyGuide(store, exam, doc, meta) {
  const subjects = await store.listSubjects(exam.id);
  if (subjects.length === 0) throw new Error(`${exam.id} has no syllabus yet`);
  const subjectIds = new Set(subjects.map((s) => s.id));
  const list = (v, ctx) => {
    if (!Array.isArray(v)) throw new Error(`${ctx} must be a list`);
    return v;
  };
  const eligibility = list(doc.eligibility, 'eligibility').map((f, i) => ({
    label: pair(f, 'label', `eligibility[${i}]`),
    value: pair(f, 'value', `eligibility[${i}]`),
  }));
  const stages = list(doc.stages, 'stages').map((f, i) => ({
    name: pair(f, 'name', `stages[${i}]`),
    detail: pair(f, 'detail', `stages[${i}]`),
  }));
  const papers = list(doc.papers, 'papers').map((p, i) => ({
    name: pair(p, 'name', `papers[${i}]`),
    durationMinutes: int(p.duration_minutes, `papers[${i}].duration_minutes`, 0, 600),
    totalMarks: int(p.total_marks, `papers[${i}].total_marks`, 0, 2000),
    ...(pair(p, 'negative', `papers[${i}]`, false) ? { negative: pair(p, 'negative', `papers[${i}]`) } : {}),
    ...(pair(p, 'note', `papers[${i}]`, false) ? { note: pair(p, 'note', `papers[${i}]`) } : {}),
    sections: list(p.sections ?? [], `papers[${i}].sections`).map((s, j) => ({
      name: pair(s, 'name', `papers[${i}].sections[${j}]`),
      questions: int(s.questions ?? 0, `papers[${i}].sections[${j}].questions`, 0, 500),
      marks: int(s.marks ?? 0, `papers[${i}].sections[${j}].marks`, 0, 2000),
    })),
  }));
  const focus = list(doc.focus ?? [], 'focus').map((f, i) => {
    if (!subjectIds.has(f.subjectId)) throw new Error(`focus[${i}]: unknown subject ${f.subjectId}`);
    return { subjectId: f.subjectId, note: pair(f, 'note', `focus[${i}]`) };
  });
  let mock;
  if (doc.mock) {
    const m = doc.mock;
    const sections = list(m.sections, 'mock.sections').map((s, i) => {
      const ids = list(s.subjectIds, `mock.sections[${i}].subjectIds`);
      if (ids.length === 0) throw new Error(`mock.sections[${i}] needs subjectIds`);
      for (const id of ids) if (!subjectIds.has(id)) throw new Error(`mock.sections[${i}]: unknown subject ${id}`);
      return { name: pair(s, 'name', `mock.sections[${i}]`), questions: int(s.questions, `mock.sections[${i}].questions`, 1, 300), subjectIds: ids };
    });
    if (sections.length === 0 || sections.length > 10) throw new Error('mock needs 1-10 sections');
    const total = sections.reduce((n, s) => n + s.questions, 0);
    if (total > 300) throw new Error('mock has more than 300 questions');
    const num = (v, ctx, fb) => {
      if (v === undefined) return fb;
      if (typeof v !== 'number' || v < 0 || v > 10) throw new Error(`${ctx} must be a number 0..10`);
      return v;
    };
    const mix = m.difficulty ?? { easy: 25, medium: 45, hard: 30 };
    for (const d of DIFFICULTIES) int(mix[d], `mock.difficulty.${d}`, 0, 100);
    mock = {
      name: pair(m, 'name', 'mock'),
      durationMinutes: int(m.duration_minutes, 'mock.duration_minutes', 1, 300),
      marksPerQuestion: num(m.marks_per_question, 'mock.marks_per_question', 1),
      negativeMark: num(m.negative_mark, 'mock.negative_mark', 0),
      difficulty: { easy: mix.easy, medium: mix.medium, hard: mix.hard },
      sections,
    };
  }
  const overview = pair(doc, 'overview', 'guide', false);
  const data = {
    examId: exam.id,
    ...(overview ? { overview } : {}),
    eligibility,
    stages,
    papers,
    focus,
    ...(mock ? { mock } : {}),
    sources: (doc.sources ?? []).filter((u) => /^https?:\/\//.test(u)).slice(0, 10),
    officialSourceFound: doc.officialSourceFound === true,
    published: true,
    ...meta,
  };
  await store.saveGuide(exam.id, data);
  return { id: exam.id, questions: mock ? mock.sections.reduce((n, s) => n + s.questions, 0) : 0 };
}

/** Exams with a syllabus but no guide yet, plus bank size per exam by difficulty. */
export async function guideStatus(store) {
  const have = new Set(await store.listGuideIds());
  const out = { guidesNeeded: [], bank: [] };
  for (const exam of await store.listExams()) {
    const subjects = await store.listSubjects(exam.id);
    if (subjects.length === 0) continue;
    if (!have.has(exam.id)) {
      out.guidesNeeded.push({
        examId: exam.id,
        name: exam.name?.en,
        subjects: subjects.map((s) => ({ id: s.id, name: s.name?.en, topics: (s.topics ?? []).map((t) => t.id) })),
      });
    }
    const sets = subjects.flatMap((s) => (s.topics ?? []).flatMap((t) => t.sets ?? []));
    const level = { easy: 0, medium: 0, hard: 0, untagged: 0 };
    for (const s of sets) level[s.level ?? 'untagged'] += s.questionCount ?? 0;
    out.bank.push({ examId: exam.id, sets: sets.length, questions: sets.reduce((n, s) => n + (s.questionCount ?? 0), 0), byLevel: level });
  }
  return out;
}

/** Hosts accepted as official sources (government / board sites only). */
export function isOfficialUrl(u) {
  if (typeof u !== 'string') return false;
  let url;
  try {
    url = new URL(u);
  } catch {
    return false;
  }
  return url.protocol === 'https:' && /(^|\.)(gov\.in|nic\.in|ac\.in)$/.test(url.hostname);
}

const PYQ_STATUS = ['official', 'copy', 'not_published', 'not_found'];

/** Real papers that are not on the board's site: a public Google Drive file (same rule in the app, pdf_files.dart). */
export function isPaperCopyUrl(u) {
  return typeof u === 'string' && /^https:\/\/drive\.google\.com\/uc\?export=download&id=[A-Za-z0-9_-]{20,60}$/.test(u);
}

/**
 * Validates and publishes pyq/{examId}: links to real previous papers and
 * answer keys. Never stores question text. Links must be on official domains;
 * status "copy" (the real paper, kept elsewhere) may use a public Drive file.
 * "official" and "copy" need at least one link. Papers that already have a
 * link or a test stay when a new list leaves them out.
 */
export async function applyPyq(store, exam, doc, meta) {
  if (!Array.isArray(doc.papers) || doc.papers.length === 0) throw new Error('papers must be a non-empty list');
  if (doc.papers.length > 60) throw new Error('at most 60 papers');
  const papers = doc.papers.map((p, i) => {
    const ctx = `papers[${i}]`;
    const year = int(p.year, `${ctx}.year`, 1990, 2100);
    if (typeof p.title !== 'string' || !p.title.trim() || p.title.length > 200) throw new Error(`${ctx}.title required (<=200)`);
    if (!PYQ_STATUS.includes(p.status)) throw new Error(`${ctx}.status must be one of ${PYQ_STATUS.join('/')}`);
    const out = { year, title: p.title.trim(), status: p.status };
    for (const k of ['paperUrl', 'keyUrl', 'sourceUrl']) {
      if (p[k] == null || p[k] === '') continue;
      if (!isOfficialUrl(p[k]) && !(p.status === 'copy' && isPaperCopyUrl(p[k]))) throw new Error(`${ctx}.${k} is not an official https link: ${p[k]}`);
      out[k] = p[k];
    }
    if (p.status === 'copy' && !out.paperUrl) throw new Error(`${ctx}: copy needs a paperUrl`);
    if (p.status === 'official' && !out.paperUrl && !out.keyUrl && !out.sourceUrl) throw new Error(`${ctx}: official needs a link`);
    if (typeof p.testSetId === 'string' && /^pyq--[a-z0-9-]{3,100}$/.test(p.testSetId)) out.testSetId = p.testSetId;
    if (out.testSetId && Number.isInteger(p.testQuestions) && p.testQuestions > 0) out.testQuestions = p.testQuestions;
    if (out.testSetId && p.answers === 'board') out.answers = 'board';
    if (typeof p.note === 'string' && p.note.trim()) out.note = p.note.trim().slice(0, 300);
    return out;
  });
  const before = await store.getDoc?.('pyq', exam.id);
  const old = before?.papers ?? [];
  for (const p of old) {
    const same = papers.find((x) => (p.paperUrl && x.paperUrl === p.paperUrl) || x.title === p.title);
    if (!same && (p.paperUrl || p.testSetId)) papers.push(p);
    else if (same && p.testSetId && !same.testSetId) {
      for (const k of ['paperUrl', 'testSetId', 'testQuestions', 'answers']) if (p[k] != null) same[k] = p[k];
      if (same.paperUrl === p.paperUrl) same.status = p.status;
    }
  }
  if (papers.length > 60) throw new Error('at most 60 papers, with the ones kept from before');
  const checkedOn = /^\d{4}-\d{2}-\d{2}$/.test(doc.checkedOn ?? '') ? doc.checkedOn : new Date().toISOString().slice(0, 10);
  await store.saveDoc('pyq', exam.id, { examId: exam.id, papers, ...(before?.practice ? { practice: before.practice } : {}), checkedOn, published: true, ...meta });
  return { id: exam.id, official: papers.filter((p) => p.status === 'official').length, total: papers.length };
}

/**
 * Publishes one practice paper written by Chakiri Sathi: a question set per
 * language, listed in pyq/{examId}.practice. It is kept apart from `papers`
 * (real previous papers) so that no app version can show it as a real one.
 * doc: { examId, paperId, title, sections: [{ name, questions }], sets: { en: [question], or: [...] } }
 */
export async function applyPractice(store, doc, meta) {
  if (!/^[a-z0-9-]{3,90}$/.test(doc.paperId ?? '')) throw new Error(`bad paperId ${doc.paperId}`);
  const title = localized(doc.title?.en, doc.title?.or);
  const sections = doc.sections.map((s) => ({ name: localized(s.name?.en, s.name?.or), questions: int(s.questions, 'section.questions', 1, 200) }));
  const total = sections.reduce((n, s) => n + s.questions, 0);
  const languages = Object.keys(doc.sets ?? {});
  if (!languages.includes('en') || languages.some((l) => !['en', 'or'].includes(l))) throw new Error('sets need en, and only en/or');
  const pyq = await store.getDoc('pyq', doc.examId);
  if (!pyq) throw new Error(`no pyq document for ${doc.examId}`);
  const sets = {};
  const write = languages.map((language) => {
    const questions = doc.sets[language].map(validateQuestion);
    if (questions.length !== total) throw new Error(`${language}: ${questions.length} questions, sections add up to ${total}`);
    if (new Set(questions.map((q) => q.id)).size !== total) throw new Error(`${language}: question id used twice`);
    sets[language] = `practice--${doc.paperId}--${language}`;
    return [sets[language], {
      examId: doc.examId, subjectId: 'practice-papers', topicId: doc.paperId, language, title,
      questions, questionCount: total, premium: false, published: true, ...meta,
    }];
  });
  for (const [id, set] of write) await store.saveDoc('questionSets', id, set);
  const { id: _, updatedAt: __, ...rest } = pyq;
  const entry = { paperId: doc.paperId, title, questions: total, sections, sets };
  const practice = [...(pyq.practice ?? []).filter((p) => p.paperId !== doc.paperId), entry];
  await store.saveDoc('pyq', doc.examId, { ...rest, practice });
  return { sets, questions: total };
}

export const EVENT_TYPES = ['notification', 'lastDate', 'exam', 'admitCard', 'result'];
const isoDay = (v) => typeof v === 'string' && /^\d{4}-\d{2}-\d{2}$/.test(v) && !Number.isNaN(Date.parse(`${v}T00:00:00Z`));
const eventKey = (e) => `${e.type}|${e.date}|${e.title.en}`;

/**
 * Validates and publishes examCalendar/{examId}: key dates of the current
 * cycle, each with its own official source link. Returns the events that
 * were not in the previous version (for push notifications).
 */
export async function applyCalendar(store, exam, doc, meta) {
  if (!Array.isArray(doc.events)) throw new Error('events must be a list');
  if (doc.events.length > 12) throw new Error('at most 12 events');
  const events = doc.events.map((e, i) => {
    const ctx = `events[${i}]`;
    if (!EVENT_TYPES.includes(e.type)) throw new Error(`${ctx}.type must be one of ${EVENT_TYPES.join('/')}`);
    if (!isoDay(e.date)) throw new Error(`${ctx}.date must be YYYY-MM-DD`);
    if (typeof e.title !== 'string' || !e.title.trim() || e.title.length > 160) throw new Error(`${ctx}.title required (<=160)`);
    if (!isOfficialUrl(e.sourceUrl)) throw new Error(`${ctx}.sourceUrl must be an official https link`);
    const title = { en: e.title.trim() };
    if (typeof e.title_or === 'string' && e.title_or.trim()) title.or = e.title_or.trim().slice(0, 160);
    const out = { type: e.type, date: e.date, title, sourceUrl: e.sourceUrl };
    if (typeof e.brief === 'string' && e.brief.trim()) {
      out.brief = { en: e.brief.trim().slice(0, 1200) };
      if (typeof e.brief_or === 'string' && e.brief_or.trim()) out.brief.or = e.brief_or.trim().slice(0, 1200);
    }
    for (const k of ['pdfUrl', 'applyUrl']) {
      if (e[k] == null || e[k] === '') continue;
      if (!isOfficialUrl(e[k])) throw new Error(`${ctx}.${k} is not an official https link: ${e[k]}`);
      out[k] = e[k];
    }
    return out;
  }).sort((a, b) => a.date.localeCompare(b.date));
  const before = await store.getDoc('examCalendar', exam.id);
  const old = new Set((before?.events ?? []).map(eventKey));
  const checkedOn = isoDay(doc.checkedOn) ? doc.checkedOn : new Date().toISOString().slice(0, 10);
  await store.saveDoc('examCalendar', exam.id, {
    examId: exam.id,
    examName: exam.name ?? { en: exam.id },
    events,
    checkedOn,
    published: true,
    ...meta,
  });
  return { id: exam.id, events, added: events.filter((e) => !old.has(eventKey(e))) };
}

const EVENT_WORD = {
  en: { notification: 'Notification', lastDate: 'Last date', exam: 'Exam', admitCard: 'Admit card', result: 'Result' },
  or: { notification: 'ବିଜ୍ଞପ୍ତି', lastDate: 'ଶେଷ ତାରିଖ', exam: 'ପରୀକ୍ଷା', admitCard: 'ଆଡମିଟ କାର୍ଡ', result: 'ଫଳାଫଳ' },
};

/** FCM v1 messages for one event: topic per exam and app language. */
export function pushMessages(examId, examName, event, { reminder = false } = {}) {
  return ['en', 'or'].map((lang) => {
    const name = examName?.[lang] ?? examName?.en ?? examId;
    const what = `${EVENT_WORD[lang][event.type]}: ${event.date}`;
    const lead = reminder ? (lang === 'or' ? 'ଆସନ୍ତାକାଲି · ' : 'Tomorrow · ') : '';
    return {
      topic: `exam-${examId}-${lang}`,
      notification: { title: name.slice(0, 100), body: `${lead}${event.title[lang] ?? event.title.en} (${what})`.slice(0, 240) },
      data: { route: '/updates', examId },
      android: { priority: 'high' },
    };
  });
}
