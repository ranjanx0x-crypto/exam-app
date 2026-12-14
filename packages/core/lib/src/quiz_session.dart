import 'models.dart';

/// Practice-mode quiz state. Pure Dart, no Flutter or Firebase, so the
/// scoring rules are unit-tested directly.
///
/// Rules: one answer per question, locked once chosen; the user can skip
/// and come back; finishing counts unanswered questions as skipped.
class QuizSession {
  QuizSession(this.set, {DateTime? startedAt})
    : startedAt = startedAt ?? DateTime.now(),
      _answers = List.filled(set.questions.length, -1);

  final QuestionSet set;
  final DateTime startedAt;
  final List<int> _answers;
  int _index = 0;
  bool _finished = false;

  int get index => _index;
  int get length => set.questions.length;
  Question get current => set.questions[_index];
  bool get finished => _finished;
  bool get isLast => _index == length - 1;

  /// Selected option for question [i], or -1.
  int answerAt(int i) => _answers[i];
  bool isAnswered(int i) => _answers[i] >= 0;
  int get answeredCount => _answers.where((a) => a >= 0).length;

  /// Locks in [option] for the current question. Returns whether it is correct.
  bool answer(int option) {
    if (_finished) throw StateError('Quiz already finished');
    if (option < 0 || option >= current.options.length) {
      throw RangeError.index(option, current.options, 'option');
    }
    if (isAnswered(_index)) throw StateError('Question already answered');
    _answers[_index] = option;
    return option == current.correctIndex;
  }

  void next() {
    if (_index < length - 1) _index++;
  }

  void previous() {
    if (_index > 0) _index--;
  }

  void goTo(int i) {
    RangeError.checkValidIndex(i, set.questions, 'i');
    _index = i;
  }

  /// Ends the quiz and returns the attempt to save.
  Attempt finish({String? languageCode}) {
    _finished = true;
    var correct = 0, wrong = 0, skipped = 0;
    for (var i = 0; i < length; i++) {
      final a = _answers[i];
      if (a < 0) {
        skipped++;
      } else if (a == set.questions[i].correctIndex) {
        correct++;
      } else {
        wrong++;
      }
    }
    return Attempt(
      setId: set.id,
      setVersion: set.version,
      examId: set.examId,
      subjectId: set.subjectId,
      topicId: set.topicId,
      title: set.title.resolve(languageCode ?? set.language),
      answers: List.unmodifiable(_answers),
      correct: correct,
      wrong: wrong,
      skipped: skipped,
      startedAt: startedAt,
    );
  }
}
