import 'package:exam_core/exam_core.dart';
import 'package:test/test.dart';

void main() {
  test('lesson: markup removed, headings pause, long text split', () {
    final long = List.filled(80, 'words here.').join(' ');
    final c = lessonSpeech(
      '## Key ideas\n\n- **Per cent** means *out of* 100.\n1. First\n\n$long',
    );
    expect(c.first.text, 'Key ideas');
    expect(c.first.pauseSeconds, 1);
    expect(c[1].text, 'Per cent means out of 100.');
    expect(c[2].text, 'First');
    expect(c.every((x) => x.text.length <= speechChunkLength), isTrue);
    expect(c.skip(3).map((x) => x.text).join(' '), long);
  });

  test('text without spaces or sentence ends is still split', () {
    final c = lessonSpeech('a' * 700);
    expect(c.map((x) => x.text).join(), 'a' * 700);
    expect(c.every((x) => x.text.length <= speechChunkLength), isTrue);
  });

  test('question: options, thinking time, then the answer', () {
    const q = Question(
      id: 'q1',
      text: 'Two plus two?',
      options: ['Three', 'Four'],
      correctIndex: 1,
      explanation: 'Count them.',
    );
    final c = questionSpeech(q, number: 3, language: 'en');
    expect(c.first.text, 'Question 3. Two plus two? A. Three. B. Four.');
    expect(c.first.pauseSeconds, 4);
    expect(c[1].text, 'Answer: B. Four.');
    expect(c.last.text, 'Count them.');
    expect(
      questionSpeech(q, number: 1, language: 'or').first.text,
      startsWith('ପ୍ରଶ୍ନ 1.'),
    );
  });

  test('lesson pages: # starts a page, old lessons stay one page', () {
    final p = lessonPages('# Start\n\nHello.\n\n## Part\n\nMore.\n# End\nBye.');
    expect(p.map((x) => x.title), ['Start', 'End']);
    expect(p.first.body, 'Hello.\n\n## Part\n\nMore.');
    final old = lessonPages('## Key ideas\n\n- One');
    expect(old, hasLength(1));
    expect(old.single.title, isNull);
    expect(lessonPages(''), hasLength(1));
  });
}
