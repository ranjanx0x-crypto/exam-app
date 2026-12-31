import assert from 'node:assert/strict';
import { describe, test } from 'node:test';

import { applyGkChapter, applyGkDaily } from '../src/gk.js';

const store = () => {
  const docs = {};
  return { docs, saveDoc: async (c, id, d) => { docs[`${c}/${id}`] = d; } };
};
const t = (k) => ({ [k]: 'English', [`${k}_or`]: 'ଓଡ଼ିଆ' });
const day = () => ({
  date: '2026-12-31',
  news: Array.from({ length: 5 }, () => ({ area: 'odisha', ...t('title'), ...t('text'), source: 'PIB', sourceUrl: 'https://pib.gov.in/x' })),
  facts: Array.from({ length: 3 }, () => ({ ...t('title'), ...t('text') })),
  quiz: Array.from({ length: 10 }, (_, i) => ({
    text: `Question ${i}`, text_or: `ପ୍ରଶ୍ନ ${i}`, ...t('explanation'),
    options: ['a', 'b', 'c', 'd'], options_or: ['କ', 'ଖ', 'ଗ', 'ଘ'], correctIndex: 2,
  })),
});
const opt = { today: '2026-12-31' };

describe('gkDaily', () => {
  test('publishes the day and a quiz per language with matching answers', async () => {
    const s = store();
    await applyGkDaily(s, day(), {}, opt);
    const d = s.docs['gkDaily/2026-12-31'];
    assert.equal(d.news.length, 5);
    const en = s.docs[`questionSets/${d.quiz.en}`].questions;
    const or = s.docs[`questionSets/${d.quiz.or}`].questions;
    en.forEach((q, i) => {
      assert.equal(q.options[q.correctIndex], 'c');
      assert.equal(or[i].options[or[i].correctIndex], 'ଗ');
      assert.equal(or[i].correctIndex, q.correctIndex);
    });
    assert.ok(new Set(en.map((q) => q.correctIndex)).size > 1);
  });
  test('writes nothing when anything is wrong', async () => {
    const bad = {
      noSource: (d) => { d.news[0].source = ''; },
      badUrl: (d) => { d.news[0].sourceUrl = 'http://x'; },
      noOdisha: (d) => { d.news.forEach((n) => { n.area = 'india'; }); },
      notOdia: (d) => { d.news[0].text_or = 'English'; },
      future: (d) => { d.date = '2027-02-01'; },
      answer: (d) => { d.quiz[9].correctIndex = 7; },
      fewFacts: (d) => { d.facts = []; },
    };
    for (const [name, f] of Object.entries(bad)) {
      const s = store();
      const d = day();
      f(d);
      await assert.rejects(applyGkDaily(s, d, {}, opt), undefined, name);
      assert.deepEqual(s.docs, {}, name);
    }
  });
});

describe('gkChapter', () => {
  const body = (w) => [1, 2, 3, 4].map((n) => `# ${w} ${n}\n${w}`).join('\n');
  const ch = { id: 'odisha-a', order: 1, ...t('title'), body: body('Page'), body_or: body('ପୃଷ୍ଠା') };
  test('needs the same pages in both languages', async () => {
    const s = store();
    assert.equal((await applyGkChapter(s, ch, {})).pages, 4);
    assert.ok(s.docs['gkLibrary/odisha-a'].published);
    await assert.rejects(applyGkChapter(store(), { ...ch, body_or: '# ପୃଷ୍ଠା' }, {}), /pages/);
  });
});
