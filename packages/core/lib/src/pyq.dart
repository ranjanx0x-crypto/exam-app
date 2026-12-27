/// Previous year papers (pyq/{examId}): links to OFFICIAL question papers and
/// answer keys only (never copies or invented papers), plus fixed practice
/// tests in the exam's pattern built from the app's own question bank.
library;

import 'dart:math';

import 'guide.dart';
import 'mock.dart';
import 'models.dart';

enum PyqStatus { official, notPublished, notFound }

PyqStatus _status(Object? raw) => switch (raw) {
  'official' => PyqStatus.official,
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
  });

  factory PyqPaper.fromMap(Map<String, Object?> m) {
    final paperUrl = _url(m['paperUrl']);
    final keyUrl = _url(m['keyUrl']);
    final sourceUrl = _url(m['sourceUrl']);
    var status = _status(m['status']);
    // "Official" without any link is not shown as official.
    if (status == PyqStatus.official &&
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
}

/// Most papers kept per exam (one exam sitting can have several papers).
const maxPyqPapers = 60;

/// pyq/{examId}: official papers, newest first.
class PyqIndex {
  const PyqIndex({required this.examId, required this.papers, this.checkedOn});

  factory PyqIndex.fromMap(String examId, Map<String, Object?> m) {
    final papers = [
      for (final p in (m['papers'] as List? ?? const []))
        if (p is Map) PyqPaper.fromMap(p.cast<String, Object?>()),
    ]..sort((a, b) => b.year.compareTo(a.year));
    return PyqIndex(
      examId: examId,
      papers: papers.take(maxPyqPapers).toList(),
      checkedOn: m['checkedOn'] is String ? m['checkedOn'] as String : null,
    );
  }

  final String examId;
  final List<PyqPaper> papers;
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
