import 'package:exam_core/exam_core.dart';
import 'package:test/test.dart';

import 'mock_test.dart' show bankSet, guideMap;

void main() {
  test(
    'index parses, sorts newest first, keeps all, demotes link-less official',
    () {
      final idx = PyqIndex.fromMap('e', {
        'checkedOn': '2026-12-15',
        'papers': [
          for (var y = 2018; y <= 2024; y++)
            {
              'year': y,
              'title': 'Paper $y',
              'status': y == 2024 ? 'official' : 'not_published',
              if (y == 2024) 'keyUrl': 'https://ossc.gov.in/key.pdf',
            },
          {'year': 2025, 'title': 'x', 'status': 'official'},
          {
            'year': 2026,
            'title': 'y',
            'status': 'official',
            'paperUrl': 'http://insecure',
          },
        ],
      });
      expect(idx.papers.length, 9);
      expect(idx.papers.first.year, 2026);
      expect(idx.papers[0].status, PyqStatus.notFound);
      expect(idx.papers[0].paperUrl, isNull);
      expect(idx.papers[1].status, PyqStatus.notFound);
      expect(idx.papers[2].status, PyqStatus.official);
      expect(idx.papers[2].keyUrl, 'https://ossc.gov.in/key.pdf');
      expect(idx.papers[3].status, PyqStatus.notPublished);
    },
  );

  test('practice papers stay apart from real papers; bad ones are skipped', () {
    final idx = PyqIndex.fromMap('e', {
      'papers': <Object?>[],
      'practice': [
        {
          'title': {'en': 'Practice Paper 1', 'or': 'ଅଭ୍ୟାସ ୧'},
          'questions': 100,
          'sections': [
            {
              'name': {'en': 'Reasoning'},
              'questions': 25,
            },
          ],
          'sets': {'en': 's--en', 'or': 's--or', 'fr': 'x'},
        },
        {'title': 'No sets'},
        {
          'sets': {'en': 'no-title'},
        },
        'junk',
      ],
    });
    expect(idx.papers, isEmpty);
    expect(idx.practice, hasLength(1));
    expect(idx.practice.single.sets, {'en': 's--en', 'or': 's--or'});
    expect(idx.practice.single.sections.single.$2, 25);
    expect(PyqIndex.fromMap('e', const {}).practice, isEmpty);
  });

  test('pattern tests are fixed, distinct and full when the bank allows', () {
    final bp = ExamGuide.fromMap('e', guideMap()).mock!;
    final bank = bankFrom([
      for (final s in bp.sections.expand((s) => s.subjectIds).toSet())
        bankSet('set-$s', s, 'en', 60),
    ]);
    final a1 = assemblePatternTest(
      blueprint: bp,
      bank: bank,
      number: 1,
      language: 'en',
    );
    final a1b = assemblePatternTest(
      blueprint: bp,
      bank: bank.reversed.toList(),
      number: 1,
      language: 'en',
      name: const LocalizedText({'en': 'Pattern test 1'}),
    );
    final a2 = assemblePatternTest(
      blueprint: bp,
      bank: bank,
      number: 2,
      language: 'en',
    );
    keys(MockPaper p) => p.items.map((i) => i.source.key).toList();
    expect(keys(a1), keys(a1b));
    expect(a1.isFull, isTrue);
    expect(keys(a1).toSet().intersection(keys(a2).toSet()), isEmpty);
    expect(a2.repeats, 0);
    expect(a1b.blueprint.name.resolve('en'), 'Pattern test 1');
    expect(
      () => assemblePatternTest(
        blueprint: bp,
        bank: bank,
        number: 6,
        language: 'en',
      ),
      throwsRangeError,
    );
  });

  test('a copy needs a link; papers of one year keep their order', () {
    final x = PyqIndex.fromMap('e', {
      'papers': [
        for (final (y, t) in [
          (2022, 'a'),
          (2024, 'b'),
          (2022, 'c'),
          (2022, 'd'),
        ])
          {
            'year': y,
            'title': t,
            'status': 'copy',
            'paperUrl': 'https://drive.google.com/uc?export=download&id=1',
            'testSetId': 's',
            'testQuestions': 95,
            'answers': 'board',
          },
        {'year': 2020, 'title': 'none', 'status': 'copy'},
      ],
    });
    expect(x.papers.map((p) => p.title), ['b', 'a', 'c', 'd', 'none']);
    expect(x.papers.first.status, PyqStatus.copy);
    expect(x.papers.first.testQuestions, 95);
    expect(x.papers.first.boardAnswers, isTrue);
    expect(x.papers.last.status, PyqStatus.notFound);
  });

  test('the page count of a full lesson survives editing the topic', () {
    final t = Topic.fromMap({
      'id': 't',
      'name': {'en': 'T'},
      'lessonPages': 10,
    }, 'x');
    expect(t.hasFullLesson, isTrue);
    expect(t.copyWith(sets: const []).toMap()['lessonPages'], 10);
    final short = Topic.fromMap({
      'id': 't',
      'name': {'en': 'T'},
    }, 'x');
    expect(short.hasFullLesson, isFalse);
    expect(short.toMap().containsKey('lessonPages'), isFalse);
  });
}
