import 'package:exam_core/exam_core.dart';
import 'package:test/test.dart';

void main() {
  test('ExamCategory parses ids and falls back to other', () {
    expect(ExamCategory.parse('odisha_state'), ExamCategory.odishaState);
    expect(ExamCategory.parse('nope'), ExamCategory.other);
    expect(ExamCategory.parse(null), ExamCategory.other);
  });

  test('isValidId', () {
    expect(isValidId('ossc-cgl_2026'), isTrue);
    for (final bad in ['', 'Has Caps', 'a/b', '-lead', 'x' * 65]) {
      expect(isValidId(bad), isFalse, reason: bad);
    }
  });

  test('Exam round-trips through toMap', () {
    const e = Exam(
      id: 'e1',
      name: LocalizedText({'en': 'OSSC CGL', 'or': 'ଓଏସଏସସି'}),
      description: LocalizedText({'en': ''}),
      order: 2,
      category: ExamCategory.odishaState,
      published: true,
    );
    final back = Exam.fromMap('e1', e.toMap());
    expect(back.name.resolve('or'), 'ଓଏସଏସସି');
    expect(back.category, ExamCategory.odishaState);
    expect(back.published, isTrue);
    expect(back.description.resolve('en'), '');
  });

  test('QuestionSet round-trips and produces its summary', () {
    final s = QuestionSet(
      id: 'set1',
      examId: 'e1',
      subjectId: 's1',
      topicId: 't1',
      title: const LocalizedText({'en': 'Set'}),
      language: 'or',
      version: 2,
      premium: true,
      published: true,
      questions: const [
        Question(id: 'q1', text: 'Q?', options: ['A', 'B'], correctIndex: 1),
      ],
    );
    final back = QuestionSet.fromMap('set1', s.toMap());
    expect(back.questions.single.correctIndex, 1);
    expect(back.published, isTrue);
    expect(s.summary.questionCount, 1);
    expect(s.summary.premium, isTrue);
  });

  test('Subject.withSetSummary inserts, replaces and moves sets', () {
    const subject = Subject(
      id: 's1',
      name: LocalizedText({'en': 'S'}),
      order: 1,
      topics: [
        Topic(id: 't1', name: LocalizedText({'en': 'T1'}), sets: []),
        Topic(id: 't2', name: LocalizedText({'en': 'T2'}), sets: []),
      ],
    );
    SetSummary sum(int n) => SetSummary(
      id: 'set1',
      title: const LocalizedText({'en': 'Set'}),
      questionCount: n,
      premium: false,
    );

    var s = subject.withSetSummary('t1', sum(5));
    expect(s.topics[0].sets.single.questionCount, 5);

    s = s.withSetSummary('t1', sum(7));
    expect(s.topics[0].sets, hasLength(1));
    expect(s.topics[0].sets.single.questionCount, 7);

    s = s.withSetSummary('t2', sum(7));
    expect(s.topics[0].sets, isEmpty);
    expect(s.topics[1].sets, hasLength(1));

    expect(() => s.withSetSummary('missing', sum(1)), throwsArgumentError);
    expect(Subject.fromMap('s1', s.toMap()).topics[1].sets.single.id, 'set1');
  });
}
