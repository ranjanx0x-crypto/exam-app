// Cleans the typed previous papers: content/papers/*.json -> content/retyped/*.json (both only on this PC).
//   node src/retype_clean.mjs
import { existsSync, mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
import { validateQuestion } from './validate.js';

const IN = new URL('../../content/papers/', import.meta.url);
const OUT = new URL('../../content/retyped/', import.meta.url);
// Statement questions of CGL 2021: the letter-code options were lost when they were typed, so the saved
// answer was always the last line. A only i, B only ii, C either, D neither, E both; null = unclear, left out.
const CODES = {
  '11-oct-2022-9-am': { 59: 'D', 61: 'E', 66: null, 68: 'B', 72: null, 74: 'A', 81: 'D', 95: 'A' },
  '12-oct-2022-9-am': { 48: 'B', 49: 'D', 64: 'D', 81: 'E', 86: 'B', 88: 'A', 90: null, 97: 'D' },
  '13-oct-2022-2-pm': { 53: 'B', 56: 'A', 62: 'A', 76: 'A', 77: 'C', 78: 'A', 90: 'D', 96: 'D' },
  '13-oct-2022-9-am': { 49: 'A', 58: 'A', 59: 'D', 65: 'D', 79: 'B', 83: 'E', 85: 'A', 95: 'D' },
  '15-oct-2022-2-pm': { 51: 'C', 64: 'D', 65: 'A', 66: null, 76: 'A', 78: 'E', 84: 'B', 99: 'E' },
  '15-oct-2022-9-am': { 50: 'A', 53: 'E', 54: 'C', 62: 'A', 74: null, 90: 'D', 91: null, 94: 'B' },
};
const LINES = ['Only conclusion i follows', 'Only conclusion ii follows', 'Either i or ii follows', 'Neither i nor ii follows', 'Both i and ii follow'];
/** Questions found wrong or unclear while checking: {paperId: {q: null | {index, why} | {text} | {options}}}. */
const fixes = existsSync(new URL('fixes.json', OUT)) ? JSON.parse(readFileSync(new URL('fixes.json', OUT), 'utf8')) : {};
const tidy = (s) => s.normalize('NFC')
  .replace(/([\u0B01-\u0B03\u0B3C\u0B3E-\u0B4D\u0B56\u0B57])\1+/g, '$1')
  .replace(/\s*\(Chosen option\)/gi, '').replace(/[ \t]+/g, ' ').replace(/ ?\n ?/g, '\n').trim();

mkdirSync(OUT, { recursive: true });
for (const f of readdirSync(IN).filter((x) => /^(ossc-|osssc-|police-si-).*\.json$/.test(x))) {
  const p = JSON.parse(readFileSync(new URL(f, IN), 'utf8'));
  const codes = CODES[p.paperId.replace('ossc-cgl-2021-held-', '')] ?? {};
  const fix = fixes[p.paperId] ?? {};
  // Papers with marked answers: kept only where Gemini, asked separately, finds the same answer.
  const whyFile = new URL(`why/${f}`, OUT);
  const why = existsSync(whyFile) ? JSON.parse(readFileSync(whyFile, 'utf8')) : {};
  const differ = [];
  const worked = [];
  const questions = [];
  for (const q0 of p.questions) {
    const n = Number(q0.id.slice(1));
    let q = { ...q0, text: tidy(q0.text), options: q0.options.map(tidy) };
    if (n in codes) {
      const order = q0.options.join(' ').match(/\(A\) ([A-E]) \(B\) ([A-E]) \(C\) ([A-E]) \(D\) ([A-E])/)?.slice(1);
      if (!codes[n]) continue;
      if (!order?.includes(codes[n])) throw new Error(`${f} q${n}: no option ${codes[n]}`);
      q = { ...q, options: order.map((l) => LINES['ABCDE'.indexOf(l)]), correctIndex: order.indexOf(codes[n]) };
      worked.push(n);
    }
    if (n in fix) {
      if (fix[n] === null) continue;
      const { index, why, text, options } = fix[n];
      if (index !== undefined) { q.correctIndex = index; worked.push(n); }
      if (why) q.explanation = why;
      if (text) q.text = text;
      if (options) q.options = options;
    }
    if (!q.explanation && why[q.id]) {
      if (why[q.id].a !== q.correctIndex + 1 || !why[q.id].why) { differ.push(n); continue; }
      q.explanation = why[q.id].why;
    }
    if (q.options.length !== 4) throw new Error(`${f} q${n}: ${q.options.length} options`);
    questions.push(validateQuestion(q));
  }
  const total = p.total ?? Math.max(...p.questions.map((q) => Number(q.id.slice(1))), ...(p.dropped ?? []).map((d) => parseInt(d, 10) || 0));
  const have = new Set(questions.map((q) => Number(q.id.slice(1))));
  const missing = Array.from({ length: total }, (_, i) => i + 1).filter((n) => !have.has(n));
  const out = { paperId: p.paperId, title: p.title, examId: p.examId, year: p.year, marked: p.answers === 'board', worked, total, missing, questions };
  writeFileSync(new URL(f, OUT), JSON.stringify(out, null, 1));
  console.log(f, questions.length, 'of', total, 'no why', questions.filter((q) => !q.explanation).length, 'answers differ', differ.length);
}

// Papers typed by hand: content/retyped/src/<paperId>.txt. First line "# title | total", then "number|answer|question|A|B|C|D|why".
const SRC = new URL('src/', OUT);
for (const f of existsSync(SRC) ? readdirSync(SRC).filter((x) => x.endsWith('.txt')) : []) {
  const [head, ...lines] = readFileSync(new URL(f, SRC), 'utf8').trim().split(/\r?\n/);
  const [, title, count] = head.match(/^# (.+) \| (\d+)$/);
  const questions = lines.map((line) => {
    const c = line.split('|').map((x) => tidy(x.replace(/\\n/g, '\n')));
    if (c.length !== 8 || !'ABCD'.includes(c[1])) throw new Error(`${f}: ${line.slice(0, 60)}`);
    return validateQuestion({ id: `q${c[0]}`, text: c[2], options: c.slice(3, 7), correctIndex: 'ABCD'.indexOf(c[1]), explanation: c[7] });
  });
  const have = new Set(questions.map((q) => Number(q.id.slice(1))));
  if (have.size !== questions.length) throw new Error(`${f}: number used twice`);
  const missing = Array.from({ length: Number(count) }, (_, i) => i + 1).filter((n) => !have.has(n));
  const paperId = f.replace('.txt', '');
  writeFileSync(new URL(`${paperId}.json`, OUT), JSON.stringify({ paperId, title, examId: 'odisha-police-constable-examination', marked: false, worked: [], total: Number(count), missing, questions }, null, 1));
  console.log(f, questions.length, 'of', count);
}
