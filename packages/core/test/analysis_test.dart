import 'package:exam_core/exam_core.dart';
import 'package:test/test.dart';

BankQuestion q(String topic, String id) => BankQuestion(
  setId: 's-$topic',
  subjectId: 'maths',
  topicId: topic,
  language: 'en',
  question: Question.fromMap({
    'id': id,
    'text': '$topic $id?',
    'options': ['A', 'B'],
    'correctIndex': 0,
  }, 'test'),
);

void main() {
  test('topicTallies counts right, wrong and skipped per topic', () {
    final t = topicTallies(
      [q('a', '1'), q('a', '2'), q('b', '1'), null],
      [0, 1, -1, 0],
    );
    final a = t[(subjectId: 'maths', topicId: 'a')]!;
    expect((a.correct, a.wrong, a.skipped, a.pct), (1, 1, 0, 50));
    final b = t[(subjectId: 'maths', topicId: 'b')]!;
    expect((b.attempted, b.skipped, b.pct), (0, 1, 0));
    expect(t, hasLength(2));
  });

  test('weak needs two answers and under 60%', () {
    expect(const Tally(wrong: 1).weak, isFalse);
    expect(const Tally(skipped: 9).weak, isFalse);
    expect(const Tally(correct: 1, wrong: 1).weak, isTrue);
    expect(const Tally(correct: 3, wrong: 2).weak, isFalse);
  });

  test('tests add up and the weakest comes first', () {
    final sum = sumTallies([
      {'x': const Tally(correct: 1, wrong: 1), 'y': const Tally(wrong: 1)},
      {'y': const Tally(wrong: 1), 'z': const Tally(correct: 5)},
    ]);
    expect(sum['y']!.wrong, 2);
    expect(weakest(sum).map((e) => e.key), ['y', 'x']);
  });
}
