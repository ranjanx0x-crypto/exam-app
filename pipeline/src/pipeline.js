// Claude API pipeline (optional, paid): exams -> syllabus -> question sets.
// The free path (Claude Code on the owner's PC) uses the same apply.js
// functions through src/local.js.
import { z } from 'zod';

import { applyExamList, applyQuestionSet, applySyllabus, nextWork } from './apply.js';
import { BudgetExceeded, Refused } from './claude.js';

export const CATEGORY_BRIEF = {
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

export const LANGUAGE_NAME = { en: 'English', or: 'Odia (ଓଡ଼ିଆ), written in Odia script' };

export class Pipeline {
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

  async ensureExams() {
    const { examsNeeded } = await nextWork(this.store, this.cfg);
    let created = 0;
    for (const { category, have, add } of examsNeeded) {
      if (created >= this.cfg.maxNewExams) break;
      const want = Math.min(add, this.cfg.maxNewExams - created);
      this.log(`Exams: ${category} has ${have.length}, adding up to ${want}`);
      try {
        const out = await this.claude.json({
          system: SYSTEM,
          schema: ExamList,
          effort: 'high',
          prompt:
            `List the ${want} most important, currently conducted exams in this category: ${CATEGORY_BRIEF[category]}.\n` +
            `Prefer exams with the most candidates from Odisha. Do not include any of these (already in the app): ` +
            `${have.join('; ') || 'none'}.\n` +
            'Give the official English name, the Odia name, a one-sentence description in English and in Odia, and the conducting body.',
        });
        const ids = await applyExamList(this.store, { category, exams: out.exams.slice(0, want) }, this.#meta());
        created += ids.length;
        this.stats.examsCreated += ids.length;
        ids.forEach((id) => this.log(`  + exam ${id}`));
      } catch (e) {
        this.#error(`exams/${category}`, e);
      }
    }
  }

  async ensureSyllabi() {
    const { syllabusNeeded } = await nextWork(this.store, this.cfg);
    const exams = await this.store.listExams();
    for (const need of syllabusNeeded.slice(0, this.cfg.maxSyllabiPerRun)) {
      const exam = exams.find((e) => e.id === need.examId);
      this.log(`Syllabus: ${need.name}`);
      try {
        const research = await this.claude.research({
          system: SYSTEM,
          prompt:
            `Find the latest official syllabus / exam pattern for "${need.name}"` +
            (need.conductingBody ? ` conducted by ${need.conductingBody}` : '') +
            '. Use the official website or official notification where possible. ' +
            'Summarise every subject (paper/section) and its topics exactly as the official syllabus lists them. ' +
            'Say clearly if you could not find an official source.',
        });
        const out = await this.claude.json({
          system: SYSTEM,
          schema: Syllabus,
          effort: 'medium',
          prompt:
            `Turn these research notes about the syllabus of "${need.name}" into a list of subjects, each with its topics, ` +
            `at most ${this.cfg.maxSubjects} subjects and ${this.cfg.maxTopicsPerSubject} topics per subject ` +
            '(merge very small topics). Give English and Odia names. Only include what the notes support.\n\n' +
            `NOTES:\n${research.text}`,
        });
        const n = await applySyllabus(
          this.store,
          exam,
          { subjects: out.subjects, sources: research.sources, officialSourceFound: out.found_official_syllabus },
          this.cfg,
          this.#meta(),
        );
        this.stats.syllabiCreated++;
        this.log(`  + ${n} subjects (${research.sources.length} sources)`);
      } catch (e) {
        this.#error(`syllabus/${need.examId}`, e);
      }
    }
  }

  async generateSets() {
    const { slots } = await nextWork(this.store, this.cfg);
    for (const { exam, subject, topic, lang } of slots.slice(0, this.cfg.maxSetsPerRun)) {
      const where = `${exam.id}/${subject.id}/${topic.id}/${lang}`;
      this.log(`Questions: ${where}`);
      try {
        const existing = await this.store.listSetsForTopic(exam.id, subject.id, topic.id);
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
            "Rules: exactly 4 options, exactly one correct; match the real exam's difficulty and style; " +
            'only well-established facts; avoid facts that change often unless certain; do not copy past papers verbatim; ' +
            'explanation of 1-3 sentences saying why the answer is right. ' +
            'Set confident=false for any question whose answer you are not fully sure of.' +
            (avoid.length ? `\nDo not repeat or closely rephrase these existing questions:\n- ${avoid.join('\n- ')}` : ''),
        });
        const r = await applyQuestionSet(
          this.store,
          { exam, subject, topic, lang, questions: out.questions },
          this.cfg,
          this.#meta(),
        );
        this.stats.setsPublished++;
        this.stats.questionsPublished += r.kept;
        this.stats.questionsDropped += r.dropped;
        this.log(`  + set ${r.id} (${r.kept} questions)`);
      } catch (e) {
        const m = /\((\d+) dropped\)/.exec(e.message);
        if (m) this.stats.questionsDropped += Number(m[1]);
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
