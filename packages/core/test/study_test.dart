import 'package:exam_core/exam_core.dart';
import 'package:test/test.dart';

Topic topic(String id, {bool withSet = false}) => Topic(
  id: id,
  name: LocalizedText({'en': id}),
  sets: withSet
      ? [
          SetSummary(
            id: '$id-set',
            title: const LocalizedText({'en': 'Set'}),
            questionCount: 5,
            premium: false,
          ),
        ]
      : const [],
);

final subjects = [
  Subject(
    id: 'gk',
    name: const LocalizedText({'en': 'GK'}),
    order: 2,
    topics: [topic('history'), topic('polity')],
  ),
  Subject(
    id: 'maths',
    name: const LocalizedText({'en': 'Maths'}),
    order: 1,
    topics: [topic('percentage', withSet: true), topic('ratio'), topic('sci')],
  ),
];

TopicProgress done(String s, String t, String on, {int? pct}) => TopicProgress(
  examId: 'e',
  subjectId: s,
  topicId: t,
  notesRead: true,
  bestPct: pct,
  completedOn: on,
);

void main() {
  test('studyOrder alternates subjects in syllabus order', () {
    expect(studyOrder(subjects).map((x) => x.$2.id), [
      'percentage',
      'history',
      'ratio',
      'polity',
      'sci',
    ]);
  });

  test('topicsPerDay from daily minutes', () {
    expect(topicsPerDay(null), 1);
    expect(topicsPerDay(30), 1);
    expect(topicsPerDay(60), 2);
    expect(topicsPerDay(90), 3);
  });

  test('fresh plan takes the first N topics', () {
    final p = buildDailyPlan(
      examId: 'e',
      subjects: subjects,
      progress: const {},
      perDay: 2,
      today: '2026-12-14',
    );
    expect(p.today.map((t) => t.topic.id), ['percentage', 'history']);
    expect(p.today.first.hasTest, isTrue);
    expect(p.today.last.hasTest, isFalse);
    expect(p.progress, 0);
    expect(p.todayComplete, isFalse);
  });

  test(
    'done today stays in today; earlier done drops out; missed roll over',
    () {
      final progress = {
        for (final x in [
          done('maths', 'percentage', '2026-12-10', pct: 40),
          done('gk', 'history', '2026-12-14', pct: 90),
        ])
          x.key: x,
      };
      final p = buildDailyPlan(
        examId: 'e',
        subjects: subjects,
        progress: progress,
        perDay: 2,
        today: '2026-12-14',
      );
      expect(p.today.map((t) => t.topic.id), ['history', 'ratio']);
      expect(p.todayDone, 1);
      expect(p.completedTopics, 2);
      expect(p.progress, closeTo(0.4, 1e-9));
      expect(p.weak.map((t) => t.topic.id), ['percentage']);
    },
  );

  test('streak keeps, grows and resets by calendar day', () {
    expect(currentStreak(5, '2026-12-13', '2026-12-14'), 5);
    expect(currentStreak(5, '2026-12-12', '2026-12-14'), 0);
    expect(currentStreak(0, null, '2026-12-14'), 0);
    expect(bumpStreak(0, null, '2026-12-14'), (1, '2026-12-14'));
    expect(bumpStreak(3, '2026-12-14', '2026-12-14'), (3, '2026-12-14'));
    expect(bumpStreak(3, '2026-12-13', '2026-12-14'), (4, '2026-12-14'));
    expect(bumpStreak(3, '2026-11-30', '2026-12-01'), (4, '2026-12-01'));
    expect(bumpStreak(3, '2026-12-10', '2026-12-14'), (1, '2026-12-14'));
  });

  test('StudyNote.fromMap parses and rejects bad data', () {
    final n = StudyNote.fromMap('e--s--t', {
      'examId': 'e',
      'subjectId': 's',
      'topicId': 't',
      'title': {'en': 'T', 'or': 'ଟି'},
      'body': {'en': '## Hi', 'or': '## ନମସ୍କାର'},
      'readMinutes': 7,
      'aiGenerated': true,
    });
    expect(n.body.resolve('or'), '## ନମସ୍କାର');
    expect(n.readMinutes, 7);
    expect(topicKey('e', 's', 't'), n.id);
    expect(() => StudyNote.fromMap('x', {'title': 'T'}), throwsFormatException);
  });
}
