import assert from 'node:assert/strict';
import { test } from 'node:test';

import { boardPaper, mergeAnswers, parseJson, stripLabels } from '../src/papers.js';

test('only complete questions with the same answer twice are kept', () => {
  const q = (n, answer, x = {}) => ({ n, question: `Q${n}`, options: ['(A) a', '(B) b', '(C) c', '(D) d'], answer, why: 'w', ...x });
  const { kept, dropped } = mergeAnswers(
    parseJson('```json\n' + JSON.stringify([q(1, 2), q(2, 3), q(3, 0), q(4, 1, { needsFigure: true }), q(5, 1, { options: ['a', 'b'] }), q(1, 2)]) + '\n```'),
    [1, 2, 3, 4, 5].map((n) => ({ n, answer: n === 1 ? 2 : n === 3 ? 0 : 1 })),
  );
  assert.deepEqual(kept.map((k) => [k.id, k.correctIndex, k.options[0]]), [['q1', 1, 'a']]);
  assert.equal(dropped.length, 5);
});

test('a paper with marked answers becomes a test with the board\'s answers', () => {
  const q = (n) => ({ id: `q${n}`, text: `Question ${n}?`, options: ['a', 'b', 'c', 'd'], correctIndex: 2 });
  const paper = { examId: 'e', paperId: 'e-2022', title: 'E 2022', year: 2022, answers: 'board', paperUrl: 'https://drive.google.com/uc?export=download&id=1xLmQMhp51OofT_dFkM0LXEsiZhyWYOEz', questions: Array.from({ length: 40 }, (_, i) => q(i)) };
  const p = boardPaper(paper);
  assert.equal(p.id, 'pyq--e-2022');
  assert.equal(p.set.questionCount, 40);
  assert.deepEqual([p.row.testSetId, p.row.testQuestions, p.row.answers, p.row.status], [p.id, 40, 'board', 'copy']);
  assert.throws(() => boardPaper({ ...paper, questions: paper.questions.slice(0, 10) }), /only 10/);
  assert.throws(() => boardPaper({ ...paper, answers: undefined }), /marked answers/);
  assert.throws(() => boardPaper({ ...paper, questions: [...paper.questions, q(1)] }), /twice/);
});

test('option labels go, answers that only look like labels stay', () => {
  assert.deepEqual(stripLabels(['(A) Both', '(B) x', '(C) (A) is true', '(D) (3) and (4)']), ['Both', 'x', '(A) is true', '(3) and (4)']);
  const plain = ['Both (A) and (R)', 'x', '(A) is true but (R) is false', '(A) is false but (R) is true'];
  assert.deepEqual(stripLabels(plain), plain);
});

test('several JSON arrays in one answer are joined', () => {
  assert.deepEqual(parseJson('[{"n":1}]\n[{"n":2}]'), [{ n: 1 }, { n: 2 }]);
});
