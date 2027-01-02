// Retyped previous papers: Chakiri Sathi's own PDF and a Take test.
//   node src/retype_publish.mjs pdf <paperId part>...    content/retyped/*.json -> content/papers-pdf/<paperId>.pdf
//   node src/retype_publish.mjs live <paperId part>...   test + list entry (push the PDFs to GitHub first)
//   node src/retype_publish.mjs hide <paperId part|all>...   takes them out of the app again
import { execFile } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readdirSync, readFileSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { promisify } from 'node:util';
import { RestStore } from './rest_store.js';

const repo = resolve(fileURLToPath(new URL('../../', import.meta.url)));
const IN = join(repo, 'content', 'retyped');
const OUT = join(repo, 'content', 'papers-pdf');
const URL_BASE = 'https://raw.githubusercontent.com/ranjanx0x-crypto/exam-app/main/content/papers-pdf/';
/** Every retyped paper, so that all can be hidden at once if a board refuses permission. */
const LIST = 'C:/Users/Sasmi/AppData/Local/Claude-Data/claude_pzs8sxrjxfjjc/side-session-notes/local_616a9d74-bcad-4184-bb32-6199e202ec35/retyped-papers.json';
const SITES = /https?:\/\/|www\.(?!gmail)|drive\.google|t\.me\/|testbook|adda ?247|oliveboard|prepp|gradeup|byju|career ?power|gk ?today|examrace|embibe|unacademy|sarkari|odishajobs|jagran|cracku|chosen option|\[obscured|\[illegible|\uFFFD/i;
// The booklet itself does not name the exam.
const UNNAMED = /constable-20[12][38]|ossc-cgl-202[34]|icds|surveyor|amin-2015|26-nov-2023/;
const EXAMS = (p) => (p.examId === 'osssc-combined-recruitment-examination-cre' && !/cre-2023/.test(p.paperId) ? [p.examId, 'osssc-revenue-inspector-ri-examination'] : [p.examId]);

const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
const maths = (s) => esc(s).replace(/\^\(([^()]{1,12})\)/g, '<sup>$1</sup>').replace(/\^(-?\d+|[a-z])/g, '<sup>$1</sup>').replace(/\n/g, '<br>');
const ranges = (list) => {
  const out = [];
  for (const n of list) {
    const last = out.at(-1);
    if (last && last[1] === n - 1) last[1] = n; else out.push([n, n]);
  }
  return out.map(([a, b]) => (a === b ? `${a}` : b === a + 1 ? `${a}, ${b}` : `${a}–${b}`)).join(', ');
};
const titleOf = (p) => `${p.title} (retyped)`;
const yearOf = (p) => Number(p.title.match(/20\d\d/g).at(-1));
const answersNote = (p) => (!p.marked ? 'Answers were worked out by AI. There is no official key.'
  : 'Answers are as marked in the paper we had, checked again by AI. This is not an official key.');

/** Questions on one passage each carry it; the PDF prints it once. */
function shorten(questions) {
  let lead;
  return questions.map((q) => {
    if (lead) {
      let n = 0;
      while (n < q.text.length && q.text[n] === lead.text[n]) n++;
      const cut = q.text.lastIndexOf('\n', n);
      if (cut > 250) return { ...q, text: `(Read the passage or directions given with question ${lead.id.slice(1)}.)\n${q.text.slice(cut + 1)}` };
    }
    lead = q;
    return q;
  });
}

export function html(p) {
  const left = p.missing.length ? `<li><b>Left out (${p.missing.length} of ${p.total}):</b> questions ${ranges(p.missing)}. They need a picture, were not clear in our copy, or have no sure answer.</li>` : `<li>All ${p.total} questions are here.</li>`;
  const font = (family, file, weight) => `@font-face{font-family:"${family}";font-weight:${weight};src:url("${pathToFileURL(join(IN, 'fonts', file))}")}`;
  return `<!doctype html><html lang="en"><meta charset="utf-8"><title>${esc(titleOf(p))}</title><style>
${font('PO', 'NotoSans-1.ttf', 400)}${font('PO', 'NotoSans-2.ttf', 700)}${font('POr', 'NotoSansOriya-1.ttf', 400)}${font('POr', 'NotoSansOriya-2.ttf', 700)}${font('PM', 'NotoSansMath-1.ttf', 400)}
@page{size:148mm 210mm;margin:12mm 10mm 14mm;@bottom-center{content:"Chakiri Sathi · retyped, not the board’s file · " counter(page) " / " counter(pages);font:7.5pt PO;color:#666}}
body{font:10.5pt/1.5 PO,POr,PM;margin:0;color:#111}h1{font-size:16pt;line-height:1.25;margin:0 0 2mm}
.brand{color:#0b5d4b;font-weight:700;margin-bottom:1mm}.note{border:1px solid #0b5d4b;border-radius:2mm;padding:2mm 3mm;font-size:9pt;margin:3mm 0 5mm}.note ul{margin:0;padding-left:4mm}
.q{break-inside:avoid;margin:0 0 4mm;display:flex;gap:2mm}.long{break-inside:auto}.n{font-weight:700;min-width:8mm}.t{flex:1}.o{margin-top:1mm}.o div{padding-left:6mm;text-indent:-6mm}
h2{font-size:13pt;break-before:page;margin:0 0 3mm}.k{columns:5;font-size:9.5pt}sup{line-height:0}</style>
<div class="brand">Chakiri Sathi</div><h1>${esc(titleOf(p))}</h1>
<div class="note"><ul><li>Retyped by Chakiri Sathi. This is not the board’s own file.</li>${left}<li>${answersNote(p)}</li>${UNNAMED.test(p.paperId) ? '<li>The booklet we had does not print the name of the exam.</li>' : ''}</ul></div>
${shorten(p.questions).map((q) => `<div class="q${q.text.length > 900 ? ' long' : ''}"><div class="n">${q.id.slice(1)}.</div><div class="t">${maths(q.text)}<div class="o">${q.options.map((o, i) => `<div>(${'ABCD'[i]}) ${maths(o)}</div>`).join('')}</div></div></div>`).join('\n')}
<h2>Answers</h2><div class="note">${answersNote(p)}</div><div class="k">${p.questions.map((q) => `<div><b>${q.id.slice(1)}</b> ${'ABCD'[q.correctIndex]}</div>`).join('')}</div></html>`;
}

function check(p) {
  const bad = p.questions.filter((q) => SITES.test(JSON.stringify(q)));
  if (bad.length) throw new Error(`${p.paperId}: site name or broken text in ${bad.map((q) => q.id)}`);
  const noWhy = p.questions.filter((q) => !q.explanation).length;
  if (noWhy) throw new Error(`${p.paperId}: ${noWhy} questions without explanation`);
  if (p.questions.length + p.missing.length !== p.total) throw new Error(`${p.paperId}: numbers do not add up`);
}

async function pdf(p) {
  const dir = mkdtempSync(join(tmpdir(), 'retype-'));
  const page = join(dir, 'p.html');
  const out = join(OUT, `${p.paperId}.pdf`);
  writeFileSync(page, html(p));
  await promisify(execFile)('C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe', ['--headless=new', '--disable-gpu', '--allow-file-access-from-files', `--user-data-dir=${join(dir, 'u')}`, '--no-pdf-header-footer', `--print-to-pdf=${out}`, pathToFileURL(page).href], { timeout: 90000 });
  console.log(`PDF ${p.paperId} ${Math.round(statSync(out).size / 1024)} KB`);
  try { rmSync(dir, { recursive: true, force: true, maxRetries: 3 }); } catch { /* Edge may still hold its profile */ }
}

async function live(store, list) {
  const saved = existsSync(LIST) ? JSON.parse(readFileSync(LIST, 'utf8')) : [];
  for (const p of list) {
    const paperUrl = `${URL_BASE}${p.paperId}.pdf`;
    const res = await fetch(paperUrl);
    const body = Buffer.from(await res.arrayBuffer());
    if (!res.ok || !body.equals(readFileSync(join(OUT, `${p.paperId}.pdf`)))) throw new Error(`${p.paperId}: the PDF on GitHub is missing or old`);
    const id = `pyq--${p.paperId}`;
    const title = titleOf(p);
    await store.saveDoc('questionSets', id, {
      examId: p.examId, subjectId: 'previous-papers', topicId: p.paperId, language: 'en', title: { en: title },
      questions: p.questions, questionCount: p.questions.length, premium: false, published: true, aiGenerated: !p.marked, runId: 'retyped',
    });
    const note = `Retyped by Chakiri Sathi, not the board's own file. ${p.missing.length ? `${p.missing.length} of ${p.total} questions are left out (listed in the PDF).` : `All ${p.total} questions.`} ${answersNote(p)}${UNNAMED.test(p.paperId) ? ' The booklet we had does not print the exam name.' : ''}`;
    if (note.length > 300) throw new Error(`note too long: ${note.length}`);
    // "not_published" is the only status whose words are true for a retyped paper in app 0.2.7.
    const row = { year: yearOf(p), title, status: 'not_published', paperUrl, testSetId: id, testQuestions: p.questions.length, note };
    for (const examId of EXAMS(p)) {
      const { id: _, updatedAt: __, ...doc } = await store.getDoc('pyq', examId);
      const papers = [...(doc.papers ?? []).filter((x) => x.testSetId !== id), row];
      if (papers.length > 60) throw new Error(`${examId}: more than 60 papers`);
      await store.saveDoc('pyq', examId, { ...doc, papers });
      const back = await store.getDoc('pyq', examId);
      if (back.papers.length !== papers.length || (back.practice?.length ?? 0) !== (doc.practice?.length ?? 0) || !back.papers.some((x) => x.testSetId === id && x.paperUrl === paperUrl)) throw new Error(`${examId}: read back differs`);
    }
    const set = await store.getDoc('questionSets', id);
    if (!set.published || JSON.stringify(set.questions.map((q) => [q.id, q.correctIndex])) !== JSON.stringify(p.questions.map((q) => [q.id, q.correctIndex]))) throw new Error(`${id}: read back differs`);
    const entry = { exams: EXAMS(p), paperId: p.paperId, title, setIds: [id], pdf: paperUrl, questions: p.questions.length, published: new Date().toISOString().slice(0, 10) };
    const at = saved.findIndex((x) => x.paperId === p.paperId);
    if (at < 0) saved.push(entry); else saved[at] = entry;
    writeFileSync(LIST, JSON.stringify(saved, null, 1));
    console.log(`LIVE ${title}: ${p.questions.length} of ${p.total}`);
  }
}

async function hide(store, parts) {
  for (const e of JSON.parse(readFileSync(LIST, 'utf8')).filter((x) => parts.includes('all') || parts.some((s) => x.paperId.includes(s)))) {
    for (const examId of e.exams) {
      const { id: _, updatedAt: __, ...doc } = await store.getDoc('pyq', examId);
      await store.saveDoc('pyq', examId, { ...doc, papers: doc.papers.filter((x) => !e.setIds.includes(x.testSetId)) });
    }
    for (const id of e.setIds) {
      const { id: _, updatedAt: __, ...set } = await store.getDoc('questionSets', id);
      await store.saveDoc('questionSets', id, { ...set, published: false });
    }
    console.log(`HIDDEN ${e.title}. Also delete content/papers-pdf/${e.paperId}.pdf and push.`);
  }
}

const [cmd, ...parts] = process.argv.slice(2);
if (!['pdf', 'live', 'hide'].includes(cmd) || !parts.length) throw new Error('use: pdf | live | hide, then parts of paper ids');
const store = new RestStore({ projectId: 'exam-app-dev-7c0de' });
if (cmd === 'hide') await hide(store, parts);
else {
  const list = readdirSync(IN).filter((f) => f.endsWith('.json') && f !== 'fixes.json' && parts.some((s) => f.includes(s))).map((f) => JSON.parse(readFileSync(join(IN, f), 'utf8')));
  list.forEach(check);
  mkdirSync(OUT, { recursive: true });
  if (cmd === 'pdf') for (let i = 0; i < list.length; i += 3) await Promise.all(list.slice(i, i + 3).map(pdf));
  else await live(store, list);
}
