// The three automatic steps: exams -> syllabus -> question sets.
// Everything written is tagged aiGenerated + model + runId so a bad batch can
// be found and unpublished later.
import { z } from 'zod';

import { BudgetExceeded, Refused } from './claude.js';
import { CATEGORIES, localized, questionKey, slugify, validateQuestion } from './validate.js';

const CATEGORY_BRIEF = {
  odisha_state: 'Odisha state government recruitment exams (for example by OSSC, OSSSC, OPSC, Odisha Police)',
  central_govt: 'Central government job exams taken by candidates from Odisha (for example SSC, Railways/RRB, banking IBPS/SBI)',
  entrance: 'National and Odisha entrance exams for higher education (for example JEE Main, NEET-UG, CUET-UG, OJEE)',
  school_board: 'School board exams for Odisha students (for example BSE Odisha Class 10, CHSE Odisha Class 12, CBSE Class 10/12)',
};

const SYSTEM =
  'You are a senior exam-preparation content author for Indian competitive and school exams, ' +
  'writing for students in Odisha. You are precise, cite official sources when researching, and never invent facts. ' +
  'Odia text must be natural, correct Odia in Odia script.';

const ExamList = z.object({
  exams: z.array(
    z.object({
      name_en: z.string(),
      name_or: z.string(),
      description_en: z.string(),
      description_or: z.string(),
      conducting_body: z.string(),
    }),
  ),
});

const Syllabus = z.object({
  found_official_syllabus: z.boolean(),
  subjects: z.array(
    z.object({
      name_en: z.string(),
      name_or: z.string(),
      topics: z.array(z.object({ name_en: z.string(), name_or: z.string() })),
    }),
  ),
});

const Questions = z.object({
  questions: z.array(
    z.object({
      text: z.string(),
      options: z.array(z.string()),
      correct_index: z.number().int(),
      explanation: z.string(),
      confident: z.boolean(),
    }),
  ),
});

const LANGUAGE_NAME = { en: 'English', or: 'Odia (ଓଡ଼ିଆ), written in Odia script' };

export class Pipeline {
  /**
   * @param {{ claude: import('./claude.js').ClaudeClient, store: any, cfg: any, runId: string, log?: Function }} deps
   */
  constructor({ claude, store, cfg, runId, log = console.log }) {
    Object.assign(this, { claude, store, cfg, runId, log });
    this.stats = { examsCreated: 0, syllabiCreated: 0, setsPublished: 0, questionsPublished: 0, questionsDropped: 0, errors: [] };
  }

  #meta() {
    return { aiGenerated: true, model: this.claude.model, runId: this.runId };
  }

  #error(where, e) {
    if (e instanceof BudgetExceeded) throw e;
    const msg = `${where}: ${e instanceof Refused ? 'refused (' + e.message + ')' : e.message}`;
    this.stats.errors.push(msg);
    this.log(`  ! ${msg}`);
  }

  /** Step 1: make sure each category has its target number of exams. */
  async ensureExams() {
    const existing = await this.store.listExams();
    const taken = new Set(existing.map((e) => e.id));
    let created = 0;
    for (const [ci, category] of CATEGORIES.filter((c) => CATEGORY_BRIEF[c]).entries()) {
      const have = existing.filter((e) => e.category === category);
      const missing = this.cfg.examsPerCategory - have.length;
      if (missing <= 0 || created >= this.cfg.maxNewExams) continue;
      const want = Math.min(missing, this.cfg.maxNewExams - created);
      this.log(`Exams: ${category} has ${have.length}, adding up to ${want}`);
      try {
        const out = await this.claude.json({
          system: SYSTEM,
          schema: ExamList,
          effort: 'high',
          prompt:
            `List the ${want} most important, currently conducted exams in this category: ${CATEGORY_BRIEF[category]}.\n` +
            `Prefer exams with the most candidates from Odisha. Do not include any of these (already in the app): ` +
            `${have.map((e) => e.name?.en ?? e.id).join('; ') || 'none'}.\n` +
            'Give the official English name, the Odia name, a one-sentence description in English and in Odia, and the conducting body.',
        });
        for (const [i, x] of out.exams.slice(0, want).entries()) {
          const id = slugify(x.name_en, taken, 'exam');
          taken.add(id);
          await this.store.createExam(id, {
            name: localized(x.name_en, x.name_or),
            description: localized(x.description_en, x.description_or),
            conductingBody: x.conducting_body,
            category,
            order: (ci + 1) * 100 + have.length + i,
            published: false, // published once its syllabus exists
            ...this.#meta(),
          });
          created++;
          this.stats.examsCreated++;
          this.log(`  + exam ${id}`);
        }
      } catch (e) {
        this.#error(`exams/${category}`, e);
      }
    }
  }

  /** Step 2: research and store the syllabus of exams that have none; then publish them. */
  async ensureSyllabi() {
    const exams = await this.store.listExams();
    let done = 0;
    for (const exam of exams) {
      if (done >= this.cfg.maxSyllabiPerRun) break;
      if ((await this.store.listSubjects(exam.id)).length > 0) continue;
      const name = exam.name?.en ?? exam.id;
      this.log(`Syllabus: ${name}`);
      try {
        const research = await this.claude.research({
          system: SYSTEM,
          prompt:
            `Find the latest official syllabus / exam pattern for "${name}"` +
            (exam.conductingBody ? ` conducted by ${exam.conductingBody}` : '') +
            '. Use the official website or official notification where possible. ' +
            'Summarise every subject (paper/section) and its topics exactly as the official syllabus lists them. ' +
            'Say clearly if you could not find an official source.',
        });
        const out = await this.claude.json({
          system: SYSTEM,
          schema: Syllabus,
          effort: 'medium',
          prompt:
            `Turn these research notes about the syllabus of "${name}" into a list of subjects, each with its topics, ` +
            `at most ${this.cfg.maxSubjects} subjects and ${this.cfg.maxTopicsPerSubject} topics per subject ` +
            '(merge very small topics). Give English and Odia names. Only include what the notes support.\n\n' +
            `NOTES:\n${research.text}`,
        });
        const subjectIds = new Set();
        const subjects = out.subjects.slice(0, this.cfg.maxSubjects).map((s, i) => {
          const id = slugify(s.name_en, subjectIds, 'subject');
          subjectIds.add(id);
          const topicIds = new Set();
          return {
            id,
            name: localized(s.name_en, s.name_or),
            order: i + 1,
            topics: s.topics.slice(0, this.cfg.maxTopicsPerSubject).map((t) => {
              const tid = slugify(t.name_en, topicIds, 'topic');
              topicIds.add(tid);
              return { id: tid, name: localized(t.name_en, t.name_or), sets: [] };
            }),
            sources: research.sources,
            officialSourceFound: out.found_official_syllabus,
            ...this.#meta(),
          };
        });
        if (subjects.length === 0 || subjects.every((s) => s.topics.length === 0)) {
          throw new Error('no subjects/topics returned');
        }
        await this.store.saveSubjects(exam.id, subjects);
        if (!exam.published && exam.aiGenerated) await this.store.setExamPublished(exam.id, true);
        done++;
        this.stats.syllabiCreated++;
        this.log(`  + ${subjects.length} subjects (${research.sources.length} sources)`);
      } catch (e) {
        this.#error(`syllabus/${exam.id}`, e);
      }
    }
  }

  /** Picks (exam, subject, topic, language) slots with the fewest sets first. */
  async #slots() {
    const slots = [];
    for (const exam of await this.store.listExams()) {
      for (const subject of await this.store.listSubjects(exam.id)) {
        for (const topic of subject.topics ?? []) {
          for (const lang of this.cfg.languages) {
            const count = (topic.sets ?? []).filter((s) => s.id.includes(`--${lang}-`)).length;
            if (count < this.cfg.maxSetsPerTopic) slots.push({ exam, subject, topic, lang, count });
          }
        }
      }
    }
    // Fewest sets first; spread across exams.
    return slots.sort((a, b) => a.count - b.count || a.exam.order - b.exam.order);
  }

  /** Step 3: generate, validate and publish question sets. */
  async generateSets() {
    const slots = await this.#slots();
    for (const { exam, subject, topic, lang, count } of slots.slice(0, this.cfg.maxSetsPerRun)) {
      const where = `${exam.id}/${subject.id}/${topic.id}/${lang}`;
      this.log(`Questions: ${where}`);
      try {
        const existing = await this.store.listSetsForTopic(exam.id, subject.id, topic.id);
        const seen = new Set(existing.flatMap((s) => (s.questions ?? []).map((q) => questionKey(q.text))));
        const avoid = existing
          .filter((s) => s.language === lang)
          .flatMap((s) => (s.questions ?? []).map((q) => q.text))
          .slice(-60);
        const out = await this.claude.json({
          system: SYSTEM,
          schema: Questions,
          effort: 'high',
          maxTokens: 32000,
          prompt:
            `Write ${this.cfg.questionsPerSet} original multiple-choice questions for students preparing for ` +
            `"${exam.name.en}". Subject: ${subject.name.en}. Topic: ${topic.name.en}.\n` +
            `Language: ${LANGUAGE_NAME[lang]} for question, options and explanation.\n` +
            'Rules: exactly 4 options, exactly one correct; match the real exam\'s difficulty and style; ' +
            'only well-established facts; avoid facts that change often unless certain; do not copy past papers verbatim; ' +
            'explanation of 1-3 sentences saying why the answer is right. ' +
            'Set confident=false for any question whose answer you are not fully sure of.' +
            (avoid.length ? `\nDo not repeat or closely rephrase these existing questions:\n- ${avoid.join('\n- ')}` : ''),
        });
        const questions = [];
        for (const [i, q] of out.questions.entries()) {
          try {
            if (!q.confident) throw new Error('model not confident');
            const v = validateQuestion({
              id: `q${i + 1}`,
              text: q.text,
              options: q.options,
              correctIndex: q.correct_index,
              explanation: q.explanation,
            });
            const key = questionKey(v.text);
            if (seen.has(key)) throw new Error('duplicate');
            seen.add(key);
            questions.push(v);
          } catch {
            this.stats.questionsDropped++;
          }
        }
        if (questions.length < this.cfg.minQuestionsPerSet) {
          throw new Error(`only ${questions.length} usable questions`);
        }
        const n = count + 1;
        const id = `${exam.id}--${topic.id}--${lang}-${n}`.slice(0, 120);
        const title = {
          en: `${topic.name.en} · Practice ${n}`,
          ...(topic.name.or ? { or: `${topic.name.or} · ଅଭ୍ୟାସ ${n}` } : {}),
        };
        const set = {
          examId: exam.id,
          subjectId: subject.id,
          topicId: topic.id,
          title,
          language: lang,
          version: 1,
          premium: false,
          published: true,
          questions,
          ...this.#meta(),
        };
        await this.store.publishSet({ id, ...set }, { id, title, questionCount: questions.length, premium: false });
        this.stats.setsPublished++;
        this.stats.questionsPublished += questions.length;
        this.log(`  + set ${id} (${questions.length} questions)`);
      } catch (e) {
        this.#error(`set/${where}`, e);
      }
    }
  }

  async run() {
    let stoppedBy = 'completed';
    try {
      await this.ensureExams();
      await this.ensureSyllabi();
      await this.generateSets();
    } catch (e) {
      if (!(e instanceof BudgetExceeded)) throw e;
      stoppedBy = 'budget';
      this.log(e.message);
    }
    const summary = {
      ...this.stats,
      stoppedBy,
      calls: this.claude.calls,
      estimatedUsd: Math.round(this.claude.spentUsd * 100) / 100,
      model: this.claude.model,
    };
    await this.store.logRun(this.runId, summary);
    return summary;
  }
}
