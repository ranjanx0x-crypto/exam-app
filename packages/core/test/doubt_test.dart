import 'package:exam_core/exam_core.dart';
import 'package:test/test.dart';

void main() {
  test('weak = marked by student or best score under 60', () {
    TopicProgress p(Map<String, Object?> m) => TopicProgress.fromMap({
      'examId': 'e',
      'subjectId': 's',
      'topicId': 't',
      ...m,
    });
    expect(p({}).weak, isFalse);
    expect(p({'markedWeak': true}).weak, isTrue);
    expect(p({'bestPct': 59}).weak, isTrue);
    expect(p({'bestPct': 59}).lowScore, isTrue);
    expect(p({'bestPct': 80}).weak, isFalse);
  });

  test('doubt parsing and cleaning', () {
    expect(Doubt.clean('  hi '), isNull);
    expect(Doubt.clean('x' * 1001), isNull);
    expect(Doubt.clean('  What is GDP?  '), 'What is GDP?');
    final open = Doubt.fromMap('d', {'text': 'Q?', 'status': 'answered'});
    expect(open.status, DoubtStatus.open);
    final done = Doubt.fromMap('d', {
      'text': 'Q?',
      'status': 'answered',
      'answer': 'A',
    });
    expect(done.status, DoubtStatus.answered);
    expect(done.answer, 'A');
  });
}
