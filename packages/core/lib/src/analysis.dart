/// Weak-area analysis from full tests: how each topic went, added up over
/// the student's tests of one exam.
library;

import 'mock.dart';

/// Right, wrong and skipped answers of one topic or section.
class Tally {
  const Tally({this.correct = 0, this.wrong = 0, this.skipped = 0});
  final int correct;
  final int wrong;
  final int skipped;

  int get attempted => correct + wrong;
  int get pct => attempted == 0 ? 0 : (correct * 100 / attempted).round();

  /// Under 60% right. One answer alone proves nothing, so two are needed.
  bool get weak => attempted >= 2 && correct * 100 < attempted * 60;

  Tally operator +(Tally o) => Tally(
    correct: correct + o.correct,
    wrong: wrong + o.wrong,
    skipped: skipped + o.skipped,
  );
}

typedef TopicTallyKey = ({String subjectId, String topicId});
typedef TopicTallies = Map<TopicTallyKey, Tally>;

/// Adds up [parts] key by key, keeping first-seen order.
Map<K, Tally> sumTallies<K>(Iterable<Map<K, Tally>> parts) {
  final out = <K, Tally>{};
  for (final p in parts) {
    p.forEach((k, t) => out[k] = (out[k] ?? const Tally()) + t);
  }
  return out;
}

/// Grades [answers] (option index, -1 = skipped) per topic. Questions that
/// are null (no longer in the bank) are left out.
TopicTallies topicTallies(List<BankQuestion?> questions, List<int> answers) =>
    sumTallies([
      for (final (i, a) in answers.indexed)
        if (i < questions.length)
          if (questions[i] case final q?)
            {
              (subjectId: q.subjectId, topicId: q.topicId): Tally(
                correct: a == q.question.correctIndex ? 1 : 0,
                wrong: a >= 0 && a != q.question.correctIndex ? 1 : 0,
                skipped: a < 0 ? 1 : 0,
              ),
            },
    ]);

/// Weak entries of [tallies], weakest first.
List<MapEntry<K, Tally>> weakest<K>(Map<K, Tally> tallies) =>
    tallies.entries.where((e) => e.value.weak).toList()..sort((a, b) {
      final byPct = a.value.pct.compareTo(b.value.pct);
      return byPct != 0 ? byPct : b.value.wrong.compareTo(a.value.wrong);
    });
