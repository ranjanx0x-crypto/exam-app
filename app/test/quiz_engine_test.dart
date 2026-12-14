import 'package:exam_app/src/features/content/domain/models.dart';
import 'package:exam_app/src/features/content/domain/quiz_session.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> q(String id, {int correct = 0, List<Object?>? options}) =>
    {
      'id': id,
      'text': 'Question $id',
      'options': options ?? ['A', 'B', 'C', 'D'],
      'correctIndex': correct,
      'explanation': 'Because.',
    };

Map<String, Object?> setMap(List<Map<String, Object?>> questions) => {
  'examId': 'e1',
  'subjectId': 's1',
  'topicId': 't1',
  'title': {'en': 'Set one', 'hi': 'सेट एक'},
  'language': 'en',
  'version': 3,
  'premium': false,
  'questions': questions,
};

void main() {
  group('LocalizedText', () {
    test('falls back to English, then any', () {
      const t = LocalizedText({'en': 'History', 'hi': 'इतिहास'});
      expect(t.resolve('hi'), 'इतिहास');
      expect(t.resolve('or'), 'History');
      expect(const LocalizedText({'hi': 'x'}).resolve('or'), 'x');
    });
    test('plain string means English; empty rejected', () {
      expect(LocalizedText.parse('Maths', 'f').resolve('en'), 'Maths');
      expect(() => LocalizedText.parse({}, 'f'), throwsFormatException);
      expect(() => LocalizedText.parse(null, 'f'), throwsFormatException);
    });
  });

  group('QuestionSet validation', () {
    test('parses a valid set', () {
      final s = QuestionSet.fromMap(
        'set1',
        setMap([q('1'), q('2', correct: 3)]),
      );
      expect(s.questions, hasLength(2));
      expect(s.version, 3);
      expect(s.title.resolve('hi'), 'सेट एक');
    });
    test('rejects bad questions', () {
      for (final bad in [
        q('1', correct: 4),
        q('1', correct: -1),
        q('1', options: ['only one']),
        q('1', options: ['A', 'A', 'B']),
        q('1', options: ['A', '', 'B']),
        q('1', options: ['A', 2, 'B']),
        {...q('1'), 'text': '  '},
      ]) {
        expect(
          () => QuestionSet.fromMap('s', setMap([bad])),
          throwsFormatException,
          reason: '$bad',
        );
      }
    });
    test('rejects empty sets and duplicate ids', () {
      expect(() => QuestionSet.fromMap('s', setMap([])), throwsFormatException);
      expect(
        () => QuestionSet.fromMap('s', setMap([q('1'), q('1')])),
        throwsFormatException,
      );
    });
    test('Firestore doubles that are whole numbers are accepted', () {
      final m = q('1')..['correctIndex'] = 2.0;
      expect(
        QuestionSet.fromMap('s', setMap([m])).questions.first.correctIndex,
        2,
      );
    });
  });

  group('QuizSession', () {
    QuizSession session() => QuizSession(
      QuestionSet.fromMap(
        'set1',
        setMap([q('1', correct: 0), q('2', correct: 1), q('3', correct: 2)]),
      ),
      startedAt: DateTime(2026),
    );

    test('scores correct, wrong and skipped', () {
      final s = session();
      expect(s.answer(0), isTrue);
      s.next();
      expect(s.answer(3), isFalse);
      s.next();
      final a = s.finish(languageCode: 'hi');
      expect((a.correct, a.wrong, a.skipped), (1, 1, 1));
      expect(a.answers, [0, 3, -1]);
      expect(a.title, 'सेट एक');
      expect(a.setVersion, 3);
      expect(a.accuracy, closeTo(1 / 3, 1e-9));
      expect(s.finished, isTrue);
    });

    test('answer is locked once chosen', () {
      final s = session()..answer(1);
      expect(() => s.answer(0), throwsStateError);
    });

    test('invalid option and answering after finish are rejected', () {
      final s = session();
      expect(() => s.answer(9), throwsRangeError);
      s.finish();
      expect(() => s.answer(0), throwsStateError);
    });

    test('navigation stays in bounds', () {
      final s = session()..previous();
      expect(s.index, 0);
      s
        ..next()
        ..next()
        ..next();
      expect(s.index, 2);
      expect(s.isLast, isTrue);
      expect(() => s.goTo(3), throwsRangeError);
    });

    test('skip then come back and answer', () {
      final s = session()
        ..next()
        ..previous()
        ..answer(0);
      expect(s.answeredCount, 1);
    });
  });
}
