import assert from 'node:assert/strict';
import { describe, test } from 'node:test';

import { BudgetExceeded, ClaudeClient, Refused } from '../src/claude.js';
import { Pipeline } from '../src/pipeline.js';
import { MemoryStore } from '../src/store.js';
import { questionKey, slugify, validateQuestion } from '../src/validate.js';

const cfg = {
  examsPerCategory: 2,
  maxNewExams: 8,
  maxSyllabiPerRun: 10,
  maxSubjects: 8,
  maxTopicsPerSubject: 10,
  maxSetsPerRun: 50,
  maxSetsPerTopic: 1,
  questionsPerSet: 4,
  minQuestionsPerSet: 2,
  languages: ['en', 'or'],
};

/** Fake Claude: answers by inspecting the prompt. */
class FakeClaude {
  model = 'fake-model';
  calls = 0;
  spentUsd = 0;
  budgetAfterCalls = Infinity;
  examCounter = 0;
  prompts = [];
  #tick() {
    this.calls++;
    if (this.calls > this.budgetAfterCalls) throw new BudgetExceeded('budget');
  }
  async research({ prompt }) {
    this.#tick();
    this.prompts.push(prompt);
    return { text: 'Official syllabus: Reasoning, General Studies', sources: ['https://example.gov.in/syllabus'] };
  }
  async json({ prompt }) {
    this.#tick();
    this.prompts.push(prompt);
    if (prompt.startsWith('List the')) {
      const n = Number(prompt.match(/List the (\d+)/)[1]);
      return {
        exams: Array.from({ length: n }, () => {
          const k = ++this.examCounter;
          return { name_en: `Exam ${k}`, name_or: `ପରୀକ୍ଷା ${k}`, description_en: 'd', description_or: 'ବ', conducting_body: 'Board' };
        }),
      };
    }
    if (prompt.startsWith('Turn these research notes')) {
      return {
        found_official_syllabus: true,
        subjects: [{ name_en: 'General Studies', name_or: 'ସାଧାରଣ ଅଧ୍ୟୟନ', topics: [{ name_en: 'History', name_or: 'ଇତିହାସ' }] }],
      };
    }
    // Questions: 2 good, 1 not confident, 1 invalid, plus a duplicate of #1.
    const lang = prompt.includes('Odia') ? 'or' : 'en';
    const q = (t, extra = {}) => ({
      text: `${t} ${lang}`,
      options: ['A', 'B', 'C', 'D'],
      correct_index: 1,
      explanation: 'because',
      confident: true,
      ...extra,
    });
    return {
      questions: [q('Q one?'), q('Q two?'), q('Unsure?', { confident: false }), q('Bad?', { correct_index: 7 }), q('Q one?')],
    };
  }
}

describe('validate', () => {
  test('slugify makes unique valid ids, incl. non-Latin input', () => {
    const taken = new Set(['ossc-cgl']);
    assert.equal(slugify('OSSC CGL', taken), 'ossc-cgl-2');
    assert.equal(slugify('ଓଡ଼ିଆ', new Set(), 'topic'), 'topic');
    assert.match(slugify('x'.repeat(200)), /^[a-z0-9][a-z0-9_-]{0,63}$/);
  });
  test('validateQuestion mirrors app rules', () => {
    const ok = { id: 'q1', text: ' Q? ', options: ['A', 'B'], correctIndex: 1 };
    assert.equal(validateQuestion(ok).text, 'Q?');
    for (const bad of [
      { ...ok, correctIndex: 2 },
      { ...ok, options: ['A'] },
      { ...ok, options: ['A', 'A'] },
      { ...ok, options: ['A', ''] },
      { ...ok, text: '  ' },
    ]) {
      assert.throws(() => validateQuestion(bad));
    }
  });
  test('questionKey ignores case, spacing and punctuation', () => {
    assert.equal(questionKey('What is X?'), questionKey('what  is x'));
  });
});

describe('pipeline', () => {
  test('full run: exams -> syllabus -> published sets in both languages', async () => {
    const store = new MemoryStore();
    const claude = new FakeClaude();
    const p = new Pipeline({ claude, store, cfg, runId: 'r1', log: () => {} });
    const s = await p.run();

    assert.equal(s.examsCreated, 8); // 4 categories x 2
    assert.equal(s.syllabiCreated, 8);
    assert.equal(s.setsPublished, 16); // 8 exams x 1 topic x 2 languages
    assert.equal(s.questionsPublished, 32); // 2 good per set
    assert.equal(s.questionsDropped, 16 * 3);
    assert.equal(s.stoppedBy, 'completed');
    assert.deepEqual(s.errors, []);

    const exams = await store.listExams();
    assert.ok(exams.every((e) => e.published && e.aiGenerated && e.runId === 'r1'));
    assert.deepEqual(
      [...new Set(exams.map((e) => e.category))].sort(),
      ['central_govt', 'entrance', 'odisha_state', 'school_board'],
    );
    const [first] = exams;
    const [subject] = await store.listSubjects(first.id);
    assert.deepEqual(subject.sources, ['https://example.gov.in/syllabus']);
    assert.equal(subject.topics[0].sets.length, 2);
    const set = store.sets.get(subject.topics[0].sets[0].id);
    assert.equal(set.published, true);
    assert.equal(set.questions.length, 2);
    assert.ok(set.questions.every((q) => q.options[q.correctIndex] === 'B'));
    assert.equal(store.runs[0].runId, 'r1');
  });

  test('second run adds nothing when targets are met (idempotent)', async () => {
    const store = new MemoryStore();
    await new Pipeline({ claude: new FakeClaude(), store, cfg, runId: 'r1', log: () => {} }).run();
    const claude2 = new FakeClaude();
    const s = await new Pipeline({ claude: claude2, store, cfg, runId: 'r2', log: () => {} }).run();
    assert.equal(s.examsCreated + s.syllabiCreated + s.setsPublished, 0);
    assert.equal(claude2.calls, 0);
  });

  test('later sets avoid existing questions (dedupe across sets)', async () => {
    const store = new MemoryStore();
    await new Pipeline({ claude: new FakeClaude(), store, cfg, runId: 'r1', log: () => {} }).run();
    const claude = new FakeClaude();
    const s = await new Pipeline({
      claude,
      store,
      cfg: { ...cfg, maxSetsPerTopic: 2 },
      runId: 'r2',
      log: () => {},
    }).run();
    // Fake returns the same questions again: all duplicates, so no new sets.
    assert.equal(s.setsPublished, 0);
    assert.ok(s.errors.every((e) => e.includes('usable questions')));
    assert.ok(claude.prompts.some((p) => p.includes('Do not repeat')));
  });

  test('budget stop is graceful and logged', async () => {
    const store = new MemoryStore();
    const claude = new FakeClaude();
    claude.budgetAfterCalls = 3;
    const s = await new Pipeline({ claude, store, cfg, runId: 'r1', log: () => {} }).run();
    assert.equal(s.stoppedBy, 'budget');
    assert.equal(store.runs.length, 1);
  });
});

describe('ClaudeClient', () => {
  function sdkStub(responses) {
    const calls = [];
    const next = async (params) => {
      calls.push(params);
      return responses.shift();
    };
    return { calls, client: { beta: { messages: { parse: next, create: next } } } };
  }
  const usage = { input_tokens: 1000, output_tokens: 1000 };

  test('json(): sends fallbacks + structured format, tracks cost', async () => {
    const { calls, client } = sdkStub([{ stop_reason: 'end_turn', usage, parsed_output: { ok: true } }]);
    const c = new ClaudeClient({ model: 'claude-opus-5-5', maxUsd: 1, client, log: () => {} });
    const { z } = await import('zod');
    const out = await c.json({ system: 's', prompt: 'p', schema: z.object({ ok: z.boolean() }) });
    assert.deepEqual(out, { ok: true });
    assert.equal(calls[0].model, 'claude-opus-5-5');
    assert.equal(calls[0].fallbacks, 'default');
    assert.deepEqual(calls[0].betas, ['server-side-fallback-2026-07-01']);
    assert.ok(calls[0].output_config.format);
    assert.ok(Math.abs(c.spentUsd - 0.024) < 1e-9); // 1000*4e-6 + 1000*20e-6
  });

  test('refusal and budget are surfaced as typed errors', async () => {
    const { client } = sdkStub([{ stop_reason: 'refusal', stop_details: { category: 'cyber' }, usage }]);
    const c = new ClaudeClient({ model: 'm', maxUsd: 1, client, log: () => {} });
    const { z } = await import('zod');
    await assert.rejects(c.json({ system: 's', prompt: 'p', schema: z.object({}) }), Refused);
    c.spentUsd = 5;
    await assert.rejects(c.json({ system: 's', prompt: 'p', schema: z.object({}) }), BudgetExceeded);
  });

  test('research(): resumes pause_turn and collects source URLs', async () => {
    const { calls, client } = sdkStub([
      { stop_reason: 'pause_turn', usage, content: [{ type: 'web_search_tool_result', content: [{ url: 'https://a.gov' }] }] },
      {
        stop_reason: 'end_turn',
        usage: { ...usage, server_tool_use: { web_search_requests: 2 } },
        content: [{ type: 'text', text: 'Syllabus...', citations: [{ url: 'https://b.gov' }] }],
      },
    ]);
    const c = new ClaudeClient({ model: 'm', maxUsd: 1, client, log: () => {} });
    const r = await c.research({ system: 's', prompt: 'p' });
    assert.equal(calls.length, 2);
    assert.equal(calls[0].tools[0].type, 'web_search_20260318');
    assert.equal(r.text, 'Syllabus...');
    assert.deepEqual(r.sources, ['https://b.gov']);
  });
});

describe('shuffleOptions', async () => {
  const { shuffleOptions } = await import('../src/validate.js');
  test('keeps the correct answer and is deterministic', () => {
    const a = shuffleOptions('Q?', ['w', 'x', 'y', 'z'], 2);
    assert.equal(a.options[a.correctIndex], 'y');
    assert.deepEqual(shuffleOptions('Q?', ['w', 'x', 'y', 'z'], 2), a);
    assert.deepEqual([...a.options].sort(), ['w', 'x', 'y', 'z']);
  });
  test('spreads answers across positions', () => {
    const pos = [0, 0, 0, 0];
    for (let i = 0; i < 400; i++) pos[shuffleOptions(`question ${i}`, ['a', 'b', 'c', 'd'], 0).correctIndex]++;
    for (const p of pos) assert.ok(p > 60, `uneven ${pos}`);
  });
  test('leaves "all of the above" questions alone', () => {
    const o = ['a', 'b', 'c', 'All of the above'];
    assert.deepEqual(shuffleOptions('Q', o, 3), { options: o, correctIndex: 3 });
  });
});
