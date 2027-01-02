/// Previous year papers (pyq/{examId}): links to real question papers and
/// answer keys (the board's own file, or a copy that is labelled as a copy;
/// never invented papers), plus fixed practice tests in the exam's pattern built from the app's own question bank.
library;

import 'dart:math';

import 'guide.dart';
import 'mock.dart';
import 'models.dart';

/// [copy]: the real paper, but the file is not on the board's own website.
enum PyqStatus { official, copy, notPublished, notFound }

PyqStatus _status(Object? raw) => switch (raw) {
  'official' => PyqStatus.official,
  'copy' => PyqStatus.copy,
  'not_published' => PyqStatus.notPublished,
  _ => PyqStatus.notFound,
};

String? _url(Object? raw) =>
    raw is String && RegExp(r'^https://[^\s]+$').hasMatch(raw) ? raw : null;

/// One past sitting of the exam and where its official paper/key is.
class PyqPaper {
  const PyqPaper({
    required this.year,
    required this.title,
    required this.status,
    this.paperUrl,
    this.keyUrl,
    this.sourceUrl,
    this.note,
    this.testSetId,
    this.testQuestions = 0,
    this.boardAnswers = false,
  });

  factory PyqPaper.fromMap(Map<String, Object?> m) {
    final paperUrl = _url(m['paperUrl']);
    final keyUrl = _url(m['keyUrl']);
    final sourceUrl = _url(m['sourceUrl']);
    var status = _status(m['status']);
    // Without any link there is no paper to show.
    if ((status == PyqStatus.official || status == PyqStatus.copy) &&
        paperUrl == null &&
        keyUrl == null &&
        sourceUrl == null) {
      status = PyqStatus.notFound;
    }
    final year = m['year'];
    return PyqPaper(
      year: year is num ? year.toInt() : 0,
      title: m['title'] is String ? m['title'] as String : '',
      status: status,
      paperUrl: paperUrl,
      keyUrl: keyUrl,
      sourceUrl: sourceUrl,
      note: m['note'] is String && (m['note'] as String).isNotEmpty
          ? m['note'] as String
          : null,
      testSetId: m['testSetId'] is String ? m['testSetId'] as String : null,
      testQuestions: m['testQuestions'] is num
          ? (m['testQuestions'] as num).toInt()
          : 0,
      boardAnswers: m['answers'] == 'board',
    );
  }

  final int year;
  final String title;
  final PyqStatus status;
  final String? paperUrl;
  final String? keyUrl;

  /// Official page the links were found on.
  final String? sourceUrl;
  final String? note;

  /// Question set made from this paper, to take it as a test in the app.
  final String? testSetId;

  /// Questions in that test (0 = not known).
  final int testQuestions;

  /// The test uses the board's own correct answers, not AI answers.
  final bool boardAnswers;
}

/// A full-length practice paper written by Chakiri Sathi (pyq/{examId}.practice).
/// Never a real previous paper, and never listed among them.
class PracticePaper {
  const PracticePaper({
    required this.title,
    required this.questions,
    required this.sections,
    required this.sets,
  });

  /// Null when the entry cannot be taken as a test.
  static PracticePaper? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final ids = raw['sets'];
    final sets = {
      if (ids is Map)
        for (final lang in const ['en', 'or'])
          if (ids[lang] case final String id when id.isNotEmpty) lang: id,
    };
    if (sets.isEmpty) return null;
    try {
      return PracticePaper(
        title: LocalizedText.parse(raw['title'], 'practice.title'),
        questions: switch (raw['questions']) {
          final num n => n.toInt(),
          _ => 0,
        },
        sections: [
          if (raw['sections'] case final List<Object?> list)
            for (final s in list)
              if (s is Map && s['questions'] is num)
                (
                  LocalizedText.parse(s['name'], 'practice.section'),
                  (s['questions'] as num).toInt(),
                ),
        ],
        sets: sets,
      );
    } on FormatException {
      return null;
    }
  }

  final LocalizedText title;
  final int questions;

  /// Section names and how many questions each has, in paper order.
  final List<(LocalizedText, int)> sections;

  /// Language code ('en', 'or') to question set id.
  final Map<String, String> sets;
}

/// Most papers kept per exam (one exam sitting can have several papers).
const maxPyqPapers = 60;

/// pyq/{examId}: official papers, newest first.
class PyqIndex {
  const PyqIndex({
    required this.examId,
    required this.papers,
    this.practice = const [],
    this.checkedOn,
  });

  factory PyqIndex.fromMap(String examId, Map<String, Object?> m) {
    final listed = [
      for (final p in (m['papers'] as List? ?? const []))
        if (p is Map) PyqPaper.fromMap(p.cast<String, Object?>()),
    ];
    // Newest first; papers of one year stay in the order they were listed.
    final papers = [
      for (final y in {
        for (final p in listed) p.year,
      }.toList()..sort((a, b) => b.compareTo(a)))
        ...listed.where((p) => p.year == y),
    ];
    return PyqIndex(
      examId: examId,
      papers: papers.take(maxPyqPapers).toList(),
      practice: [
        for (final p in (m['practice'] as List? ?? const []))
          if (PracticePaper.tryParse(p) case final PracticePaper paper) paper,
      ],
      checkedOn: m['checkedOn'] is String ? m['checkedOn'] as String : null,
    );
  }

  final String examId;
  final List<PyqPaper> papers;

  /// Papers written by Chakiri Sathi.
  final List<PracticePaper> practice;
  final String? checkedOn;
}

/// Number of pattern practice tests offered per exam.
const patternTestCount = 5;

/// Pattern practice test [number] (1-based): the same paper for every
/// student, so scores can be compared and the test retaken. Tests 1..N are
/// built in order, each preferring questions not used by the earlier ones.
/// Questions are the app's own (AI-written), not real past questions.
MockPaper assemblePatternTest({
  required MockBlueprint blueprint,
  required List<BankQuestion> bank,
  required int number,
  required String language,
  LocalizedText? name,
}) {
  if (number < 1 || number > patternTestCount) {
    throw RangeError.range(number, 1, patternTestCount, 'number');
  }
  final sorted = [...bank]..sort((a, b) => a.key.compareTo(b.key));
  final used = <String>{};
  late MockPaper paper;
  for (var n = 1; n <= number; n++) {
    paper = assembleMock(
      blueprint: blueprint,
      bank: sorted,
      seen: used,
      language: language,
      random: Random(7919 * n),
    );
    used.addAll(paper.items.map((i) => i.source.key));
  }
  final bp = name == null
      ? blueprint
      : MockBlueprint(
          name: name,
          durationMinutes: blueprint.durationMinutes,
          marksPerQuestion: blueprint.marksPerQuestion,
          negativeMark: blueprint.negativeMark,
          sections: blueprint.sections,
          mix: blueprint.mix,
        );
  return MockPaper(
    blueprint: bp,
    // Earlier pattern tests are not "seen" by the student: no repeat marks.
    items: [
      for (final i in paper.items)
        MockItem(section: i.section, source: i.source),
    ],
    durationSeconds: paper.durationSeconds,
  );
}
