// Entry point: `node src/run.js [--dry-run]`
// Env: ANTHROPIC_API_KEY, FIREBASE_SERVICE_ACCOUNT (JSON), optional limits below.
import { ClaudeClient } from './claude.js';
import { Pipeline } from './pipeline.js';
import { FirestoreStore, MemoryStore } from './store.js';

const env = process.env;
const num = (name, def) => {
  const v = env[name];
  if (v === undefined || v === '') return def;
  const n = Number(v);
  if (!Number.isFinite(n) || n < 0) throw new Error(`${name} must be a non-negative number`);
  return n;
};

export function configFromEnv() {
  return {
    model: env.CLAUDE_MODEL || 'claude-opus-5-5',
    maxUsd: num('MAX_USD_PER_RUN', 3),
    examsPerCategory: num('EXAMS_PER_CATEGORY', 4),
    maxNewExams: num('MAX_NEW_EXAMS_PER_RUN', 8),
    maxSyllabiPerRun: num('MAX_SYLLABI_PER_RUN', 3),
    maxSubjects: num('MAX_SUBJECTS', 8),
    maxTopicsPerSubject: num('MAX_TOPICS_PER_SUBJECT', 10),
    maxSetsPerRun: num('MAX_SETS_PER_RUN', 8),
    maxSetsPerTopic: num('MAX_SETS_PER_TOPIC', 5),
    questionsPerSet: num('QUESTIONS_PER_SET', 15),
    minQuestionsPerSet: num('MIN_QUESTIONS_PER_SET', 8),
    languages: (env.LANGUAGES || 'en,or').split(',').map((s) => s.trim()).filter(Boolean),
  };
}

async function main() {
  const dryRun = process.argv.includes('--dry-run');
  const cfg = configFromEnv();
  const missing = ['ANTHROPIC_API_KEY', ...(dryRun ? [] : ['FIREBASE_SERVICE_ACCOUNT'])].filter((k) => !env[k]);
  if (missing.length) {
    console.error(`Missing secrets: ${missing.join(', ')}. See docs/CONTENT_PIPELINE.md.`);
    process.exit(2);
  }
  const store = dryRun ? new MemoryStore() : new FirestoreStore(env.FIREBASE_SERVICE_ACCOUNT);
  const runId = `${new Date().toISOString().replace(/[:.]/g, '-')}${env.GITHUB_RUN_ID ? '-gh' + env.GITHUB_RUN_ID : ''}`;
  console.log(`Run ${runId} · model ${cfg.model} · budget $${cfg.maxUsd} · ${dryRun ? 'DRY RUN (nothing written)' : 'project ' + store.projectId}`);
  const pipeline = new Pipeline({ claude: new ClaudeClient({ model: cfg.model, maxUsd: cfg.maxUsd }), store, cfg, runId });
  const summary = await pipeline.run();
  console.log(JSON.stringify(summary, null, 2));
  if (env.GITHUB_STEP_SUMMARY) {
    const { appendFileSync } = await import('node:fs');
    appendFileSync(
      env.GITHUB_STEP_SUMMARY,
      `## Content pipeline ${runId}\n\n| | |\n|---|---|\n` +
        Object.entries(summary)
          .filter(([k]) => k !== 'errors')
          .map(([k, v]) => `| ${k} | ${v} |`)
          .join('\n') +
        (summary.errors.length ? `\n\n### Errors\n${summary.errors.map((e) => `- ${e}`).join('\n')}\n` : '\n'),
    );
  }
  // Fail the job only if nothing at all was produced and there were errors.
  const produced = summary.examsCreated + summary.syllabiCreated + summary.setsPublished;
  if (produced === 0 && summary.errors.length > 0) process.exit(1);
}

if (import.meta.url === `file://${process.argv[1].replace(/\\/g, '/')}` || process.argv[1]?.endsWith('run.js')) {
  main().catch((e) => {
    console.error(e);
    process.exit(1);
  });
}
