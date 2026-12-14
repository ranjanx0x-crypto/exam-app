import 'dart:math';

import 'package:exam_core/exam_core.dart';
import 'package:test/test.dart';

Map<String, Object?> guideMap() => {
  'overview': {'en': 'Overview', 'or': 'ସାରାଂଶ'},
  'eligibility': [
    {
      'label': {'en': 'Age'},
      'value': {'en': '21-38'},
    },
  ],
  'stages': [
    {
      'name': {'en': 'Prelims'},
      'detail': {'en': 'Screening'},
    },
  ],
  'papers': [
    {
      'name': {'en': 'Prelims'},
      'durationMinutes': 120,
      'totalMarks': 100,
      'negative': {'en': '0.25 per wrong'},
      'sections': [
        {
          'name': {'en': 'GS'},
          'questions': 100,
          'marks': 100,
        },
      ],
    },
  ],
  'focus': [
    {
      'subjectId': 'maths',
      'note': {'en': 'Arithmetic heavy'},
    },
  ],
  'mock': {
    'name': {'en': 'Prelims mock'},
    'durationMinutes': 10,
    'marksPerQuestion': 2,
    'negativeMark': 0.5,
    'difficulty': {'easy': 20, 'medium': 40, 'hard': 40},
    'sections': [
      {
        'name': {'en': 'Maths'},
        'questions': 5,
        'subjectIds': ['maths'],
      },
      {
        'name': {'en': 'GK'},
        'questions': 5,
        'subjectIds': ['gk'],
      },
    ],
  },
  'officialSourceFound': true,
  'sources': ['https://example.org'],
};

QuestionSet bankSet(String id, String subject, String lang, int n) =>
    QuestionSet(
      id: id,
      examId: 'e',
      subjectId: subject,
      topicId: 't',
      title: const LocalizedText({'en': 'x'}),
      language: lang,
      version: 1,
      premium: false,
      questions: [
        for (var i = 0; i < n; i++)
          Question(
            id: 'q$i',
            text: '$id $i',
            options: const ['A', 'B', 'C', 'D'],
            correctIndex: i % 4,
            difficulty: Difficulty.values[i % 3],
          ),
      ],
    );

void main() {
  test('guide parses all parts', () {
    final g = ExamGuide.fromMap('e', guideMap());
    expect(g.overview!.resolve('or'), 'ସାରାଂଶ');
    expect(g.eligibility.single.value.resolve('en'), '21-38');
    expect(g.papers.single.questionCount, 100);
    expect(g.focus['maths']!.resolve('en'), 'Arithmetic heavy');
    final m = g.mock!;
    expect(m.questionCount, 10);
    expect(m.maxScore, 20);
    expect(m.mix[Difficulty.hard], 40);
    expect(g.officialSourceFound, isTrue);
  });

  test('guide rejects bad mock', () {
    final bad = guideMap()
      ..['mock'] = {
        'name': 'x',
        'durationMinutes': 0,
        'sections': [
          {'name': 'a', 'questions': 1},
        ],
      };
    expect(() => ExamGuide.fromMap('e', bad), throwsFormatException);
  });

  test('difficulty defaults to medium; easyToHard is stable', () {
    final s = QuestionSet.fromMap('s', {
      'examId': 'e',
      'subjectId': 's',
      'topicId': 't',
      'title': 'x',
      'language': 'en',
      'questions': [
        {
          'id': 'a',
          'text': 'a',
          'options': ['1', '2'],
          'correctIndex': 0,
          'difficulty': 'hard',
        },
        {
          'id': 'b',
          'text': 'b',
          'options': ['1', '2'],
          'correctIndex': 0,
        },
        {
          'id': 'c',
          'text': 'c',
          'options': ['1', '2'],
          'correctIndex': 0,
          'difficulty': 'easy',
        },
        {
          'id': 'd',
          'text': 'd',
          'options': ['1', '2'],
          'correctIndex': 0,
        },
      ],
    });
    expect(s.questions[1].difficulty, Difficulty.medium);
    expect(s.easyToHard().questions.map((q) => q.id), ['c', 'b', 'd', 'a']);
  });

  group('assembleMock', () {
    final bp = ExamGuide.fromMap('e', guideMap()).mock!;
    final bank = bankFrom([
      bankSet('m-en', 'maths', 'en', 30),
      bankSet('g-en', 'gk', 'en', 30),
      bankSet('g-or', 'gk', 'or', 30),
    ]);

    test('full paper, sections from their subjects, no repeats', () {
      final p = assembleMock(
        blueprint: bp,
        bank: bank,
        seen: {},
        language: 'or',
        random: Random(1),
      );
      expect(p.items.length, 10);
      expect(p.isFull, isTrue);
      expect(p.durationSeconds, 600);
      expect(p.items.map((i) => i.source.key).toSet().length, 10);
      for (final i in p.sectionItems(0)) {
        expect(p.items[i].source.subjectId, 'maths');
      }
      // GK prefers the user's language.
      for (final i in p.sectionItems(1)) {
        expect(p.items[i].source.language, 'or');
      }
      // Mix 20/40/40 of 5 = 1 easy, 2 medium (+ rounding), 2 hard.
      final diffs = [
        for (final i in p.sectionItems(0)) p.items[i].question.difficulty,
      ];
      expect(diffs.where((d) => d == Difficulty.hard).length, 2);
      expect(diffs.first, Difficulty.easy);
    });

    test('successive mocks never repeat until the bank runs out', () {
      final seen = <String>{};
      for (var n = 0; n < 6; n++) {
        final p = assembleMock(
          blueprint: bp,
          bank: bank,
          seen: seen,
          language: 'en',
          random: Random(n),
        );
        expect(p.repeats, 0, reason: 'mock $n');
        seen.addAll(p.items.map((i) => i.source.key));
      }
      expect(seen.length, 60);
    });

    test('short bank: fewer questions, time cut, repeats flagged', () {
      final small = bankFrom([bankSet('m', 'maths', 'en', 3)]);
      final p = assembleMock(
        blueprint: bp,
        bank: small,
        seen: {'m#q0'},
        language: 'en',
      );
      expect(p.items.length, 3);
      expect(p.shortBy, 7);
      expect(p.repeats, 1);
      expect(p.durationSeconds, 180);
    });
  });

  group('MockSession', () {
    final bp = ExamGuide.fromMap('e', guideMap()).mock!;
    final bank = bankFrom([
      bankSet('m', 'maths', 'en', 5),
      bankSet('g', 'gk', 'en', 5),
    ]);
    MockSession start() {
      final p = assembleMock(
        blueprint: bp,
        bank: bank,
        seen: {},
        language: 'en',
        random: Random(3),
      );
      return MockSession(p, startedAt: DateTime(2026, 1, 1, 10));
    }

    test('palette states, change and clear answers', () {
      final s = start();
      expect(s.stateOf(0), PaletteState.notAnswered);
      expect(s.stateOf(1), PaletteState.notVisited);
      s.select(1);
      s.select(2);
      expect(s.answerAt(0), 2);
      expect(s.stateOf(0), PaletteState.answered);
      s.toggleMark();
      expect(s.stateOf(0), PaletteState.answeredMarked);
      s.next();
      s.toggleMark();
      expect(s.stateOf(1), PaletteState.marked);
      s.clear();
      expect(s.answerAt(1), -1);
      expect(s.markedCount, 2);
    });

    test('negative marking and section analysis', () {
      final s = start();
      // Section 0: answer all correctly; section 1: one wrong, rest skipped.
      for (final i in s.paper.sectionItems(0)) {
        s.goTo(i);
        s.select(s.current.question.correctIndex);
      }
      final g = s.paper.sectionItems(1).first;
      s.goTo(g);
      s.select((s.current.question.correctIndex + 1) % 4);
      final r = s.submit(now: DateTime(2026, 1, 1, 10, 4));
      expect(r.sections.length, 2);
      expect(r.sections[0].score, 10);
      expect(r.sections[1].score, -0.5);
      expect(r.sections[1].skipped, 4);
      expect(r.score, 9.5);
      expect(r.maxScore, 20);
      expect(r.timeTakenSeconds, 240);
      expect(() => s.select(0), throwsStateError);
    });

    test('timer: remaining and deadline', () {
      final s = start();
      expect(
        s.remaining(DateTime(2026, 1, 1, 10, 9)),
        const Duration(minutes: 1),
      );
      expect(s.remaining(DateTime(2026, 1, 1, 11)), Duration.zero);
      final r = s.submit(now: DateTime(2026, 1, 1, 11), auto: true);
      expect(r.autoSubmitted, isTrue);
      expect(r.timeTakenSeconds, 600);
    });
  });
}
