import assert from 'node:assert/strict';
import { test } from 'node:test';

import { mergeAnswers, parseJson } from '../src/papers.js';

test('only complete questions with the same answer twice are kept', () => {
  const q = (n, answer, x = {}) => ({ n, question: `Q${n}`, options: ['(A) a', 'b', 'c', 'd'], answer, why: 'w', ...x });
  const { kept, dropped } = mergeAnswers(
    parseJson('```json\n' + JSON.stringify([q(1, 2), q(2, 3), q(3, 0), q(4, 1, { needsFigure: true }), q(5, 1, { options: ['a', 'b'] }), q(1, 2)]) + '\n```'),
    [1, 2, 3, 4, 5].map((n) => ({ n, answer: n === 1 ? 2 : n === 3 ? 0 : 1 })),
  );
  assert.deepEqual(kept.map((k) => [k.id, k.correctIndex, k.options[0]]), [['q1', 1, 'a']]);
  assert.equal(dropped.length, 5);
});
