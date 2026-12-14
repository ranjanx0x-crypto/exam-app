/// Mock tests: assembled from the exam's question bank by the guide's
/// blueprint, timed, graded on device with negative marking.
library;

import 'dart:math';

import 'guide.dart';
import 'models.dart';

/// A question in the bank, with where it came from.
class BankQuestion {
  const BankQuestion({
    required this.setId,
    required this.subjectId,
    required this.topicId,
    required this.language,
    required this.question,
  });

  final String setId;
  final String subjectId;
  final String topicId;
  final String language;
  final Question question;

  /// Stable id used for the "seen" list: `setId#questionId`.
  String get key => '$setId#${question.id}';
}

/// Flattens published sets into bank questions.
List<BankQuestion> bankFrom(Iterable<QuestionSet> sets) => [
  for (final s in sets)
    for (final q in s.questions)
      BankQuestion(
        setId: s.id,
        subjectId: s.subjectId,
        topicId: s.topicId,
        language: s.language,
        question: q,
      ),
];

class MockItem {
  const MockItem({
    required this.section,
    required this.source,
    this.repeat = false,
  });
  final int section;
  final BankQuestion source;

  /// The user has seen this question in an earlier mock.
  final bool repeat;
  Question get question => source.question;
}

/// An assembled mock, ready to run.
class MockPaper {
  const MockPaper({
    required this.blueprint,
    required this.items,
    required this.durationSeconds,
  });

  final MockBlueprint blueprint;
  final List<MockItem> items;
  final int durationSeconds;

  int get repeats => items.where((i) => i.repeat).length;
  int get fresh => items.length - repeats;

  /// Questions the real paper has but the bank could not supply yet.
  int get shortBy => blueprint.questionCount - items.length;
  bool get isFull => shortBy == 0;

  /// Indices of [items] in section [s].
  List<int> sectionItems(int s) => [
    for (var i = 0; i < items.length; i++)
      if (items[i].section == s) i,
  ];
}

/// Builds a mock: per section, questions from its subjects in the blueprint's
/// difficulty mix. Order of preference: unseen in [language], unseen in any
/// language, then (only if the bank runs out) seen ones, marked as repeats.
/// If the bank is still smaller than the real paper, the mock is shorter and
/// its time is cut in proportion.
MockPaper assembleMock({
  required MockBlueprint blueprint,
  required List<BankQuestion> bank,
  required Set<String> seen,
  required String language,
  Random? random,
}) {
  final rnd = random ?? Random();
  final used = <String>{};
  final items = <MockItem>[];
  for (final (si, spec) in blueprint.sections.indexed) {
    final pool =
        bank
            .where((b) => spec.subjectIds.contains(b.subjectId))
            .where((b) => !used.contains(b.key))
            .toList()
          ..shuffle(rnd);
    // Tiers: 0 unseen+lang, 1 unseen other lang, 2 seen+lang, 3 seen other.
    int tier(BankQuestion b) =>
        (seen.contains(b.key) ? 2 : 0) + (b.language == language ? 0 : 1);
    final picked = <BankQuestion>[];
    final totalMix = blueprint.mix.values.fold(0, (a, b) => a + b);
    // Target per difficulty, rounding so the sum is exact.
    final targets = <Difficulty, int>{};
    var assigned = 0;
    for (final d in Difficulty.values) {
      final t = totalMix == 0
          ? 0
          : (spec.questions * (blueprint.mix[d] ?? 0) / totalMix).floor();
      targets[d] = t;
      assigned += t;
    }
    targets[Difficulty.medium] =
        targets[Difficulty.medium]! + spec.questions - assigned;
    // Unseen questions first (in the difficulty mix, then any difficulty);
    // seen ones only once no unseen question is left for this section.
    for (final tiers in const [
      [0, 1],
      [2, 3],
    ]) {
      if (picked.length >= spec.questions) break;
      for (final t in tiers) {
        for (final d in Difficulty.values) {
          final want = min(
            targets[d]! -
                picked.where((p) => p.question.difficulty == d).length,
            spec.questions - picked.length,
          );
          if (want <= 0) continue;
          picked.addAll(
            pool
                .where((b) => tier(b) == t && b.question.difficulty == d)
                .where((b) => !picked.contains(b))
                .take(want),
          );
        }
      }
      if (picked.length < spec.questions) {
        final rest =
            pool
                .where((b) => tiers.contains(tier(b)) && !picked.contains(b))
                .toList()
              ..sort((a, b) => tier(a).compareTo(tier(b)));
        picked.addAll(rest.take(spec.questions - picked.length));
      }
    }
    picked.sort(
      (a, b) =>
          a.question.difficulty.index.compareTo(b.question.difficulty.index),
    );
    for (final b in picked) {
      used.add(b.key);
      items.add(MockItem(section: si, source: b, repeat: seen.contains(b.key)));
    }
  }
  final full = blueprint.durationMinutes * 60;
  final secs = blueprint.questionCount == 0
      ? full
      : (full * items.length / blueprint.questionCount).ceil();
  return MockPaper(
    blueprint: blueprint,
    items: items,
    durationSeconds: items.length == blueprint.questionCount
        ? full
        : max(60, secs),
  );
}

/// Palette state of one question.
enum PaletteState { notVisited, notAnswered, answered, marked, answeredMarked }

class SectionScore {
  const SectionScore({
    required this.name,
    required this.correct,
    required this.wrong,
    required this.skipped,
    required this.score,
    required this.maxScore,
  });
  final LocalizedText name;
  final int correct;
  final int wrong;
  final int skipped;
  final double score;
  final double maxScore;
  int get total => correct + wrong + skipped;
  double get accuracy => correct + wrong == 0 ? 0 : correct / (correct + wrong);
}

class MockResult {
  const MockResult({
    required this.sections,
    required this.answers,
    required this.timeTakenSeconds,
    required this.autoSubmitted,
  });
  final List<SectionScore> sections;
  final List<int> answers;
  final int timeTakenSeconds;
  final bool autoSubmitted;

  int get correct => sections.fold(0, (n, s) => n + s.correct);
  int get wrong => sections.fold(0, (n, s) => n + s.wrong);
  int get skipped => sections.fold(0, (n, s) => n + s.skipped);
  int get total => correct + wrong + skipped;
  double get score => sections.fold(0.0, (n, s) => n + s.score);
  double get maxScore => sections.fold(0.0, (n, s) => n + s.maxScore);
  double get accuracy => correct + wrong == 0 ? 0 : correct / (correct + wrong);
}

/// Exam-hall rules: answers can be changed or cleared until submit; any
/// question can be marked for review; time runs out → auto-submit.
class MockSession {
  MockSession(this.paper, {DateTime? startedAt})
    : startedAt = startedAt ?? DateTime.now(),
      _answers = List.filled(paper.items.length, -1),
      _marked = List.filled(paper.items.length, false),
      _visited = List.filled(paper.items.length, false) {
    if (paper.items.isNotEmpty) _visited[0] = true;
  }

  final MockPaper paper;
  final DateTime startedAt;
  final List<int> _answers;
  final List<bool> _marked;
  final List<bool> _visited;
  int _index = 0;
  MockResult? _result;

  int get length => paper.items.length;
  int get index => _index;
  MockItem get current => paper.items[_index];
  MockResult? get result => _result;
  bool get submitted => _result != null;
  DateTime get deadline =>
      startedAt.add(Duration(seconds: paper.durationSeconds));

  int answerAt(int i) => _answers[i];
  bool isMarked(int i) => _marked[i];
  int get answeredCount => _answers.where((a) => a >= 0).length;
  int get markedCount => _marked.where((m) => m).length;

  Duration remaining(DateTime now) {
    final r = deadline.difference(now);
    return r.isNegative ? Duration.zero : r;
  }

  PaletteState stateOf(int i) {
    final answered = _answers[i] >= 0;
    if (_marked[i]) {
      return answered ? PaletteState.answeredMarked : PaletteState.marked;
    }
    if (answered) return PaletteState.answered;
    return _visited[i] ? PaletteState.notAnswered : PaletteState.notVisited;
  }

  void _open() {
    if (submitted) throw StateError('Mock already submitted');
  }

  void select(int option) {
    _open();
    if (option < 0 || option >= current.question.options.length) {
      throw RangeError.index(option, current.question.options, 'option');
    }
    _answers[_index] = option;
  }

  void clear() {
    _open();
    _answers[_index] = -1;
  }

  void toggleMark() {
    _open();
    _marked[_index] = !_marked[_index];
  }

  void goTo(int i) {
    RangeError.checkValidIndex(i, paper.items, 'i');
    _index = i;
    _visited[i] = true;
  }

  void next() {
    if (_index < length - 1) goTo(_index + 1);
  }

  void previous() {
    if (_index > 0) goTo(_index - 1);
  }

  MockResult submit({DateTime? now, bool auto = false}) {
    if (_result != null) return _result!;
    final bp = paper.blueprint;
    final sections = <SectionScore>[];
    for (var s = 0; s < bp.sections.length; s++) {
      var c = 0, w = 0, k = 0;
      for (final i in paper.sectionItems(s)) {
        final a = _answers[i];
        if (a < 0) {
          k++;
        } else if (a == paper.items[i].question.correctIndex) {
          c++;
        } else {
          w++;
        }
      }
      if (c + w + k == 0) continue;
      sections.add(
        SectionScore(
          name: bp.sections[s].name,
          correct: c,
          wrong: w,
          skipped: k,
          score: c * bp.marksPerQuestion - w * bp.negativeMark,
          maxScore: (c + w + k) * bp.marksPerQuestion,
        ),
      );
    }
    final taken = (now ?? DateTime.now()).difference(startedAt).inSeconds;
    return _result = MockResult(
      sections: sections,
      answers: List.unmodifiable(_answers),
      timeTakenSeconds: taken.clamp(0, paper.durationSeconds),
      autoSubmitted: auto,
    );
  }
}
