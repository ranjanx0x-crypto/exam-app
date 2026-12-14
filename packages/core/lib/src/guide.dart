/// Exam guide (examGuides/{examId}): eligibility, stages, paper pattern,
/// syllabus focus and the blueprint mock tests are built from.
library;

import 'models.dart';

LocalizedText _text(Object? raw, String ctx) => LocalizedText.parse(raw, ctx);

LocalizedText? _optText(Object? raw, String ctx) {
  if (raw == null) return null;
  if (raw is String && raw.trim().isEmpty) return null;
  if (raw is Map && raw.values.every((v) => v is! String || v.isEmpty)) {
    return null;
  }
  return LocalizedText.parse(raw, ctx);
}

List<Map<String, Object?>> _list(Object? raw) => [
  if (raw is List)
    for (final e in raw)
      if (e is Map) e.cast<String, Object?>(),
];

int _num(Object? v, String ctx, {int min = 0, int max = 100000}) {
  if (v is num && v == v.roundToDouble() && v >= min && v <= max) {
    return v.toInt();
  }
  throw FormatException('$ctx must be an integer in $min..$max');
}

double _dbl(Object? v, String ctx, {double fallback = 0}) {
  if (v == null) return fallback;
  if (v is num && v >= 0 && v <= 10) return v.toDouble();
  throw FormatException('$ctx must be a number in 0..10');
}

/// A labelled fact, e.g. "Age limit" → "21–38 years".
class GuideFact {
  const GuideFact(this.label, this.value);
  final LocalizedText label;
  final LocalizedText value;
}

class PaperSection {
  const PaperSection({
    required this.name,
    required this.questions,
    required this.marks,
  });
  final LocalizedText name;
  final int questions;
  final int marks;
}

/// One paper of the real exam, for the pattern table.
class ExamPaper {
  const ExamPaper({
    required this.name,
    required this.durationMinutes,
    required this.totalMarks,
    required this.sections,
    this.negative,
    this.note,
  });
  final LocalizedText name;
  final int durationMinutes;
  final int totalMarks;
  final List<PaperSection> sections;

  /// Negative marking rule in words, e.g. "0.25 per wrong answer".
  final LocalizedText? negative;
  final LocalizedText? note;

  int get questionCount => sections.fold(0, (n, s) => n + s.questions);
}

/// Mock section: how many questions, drawn from which syllabus subjects.
class MockSectionSpec {
  const MockSectionSpec({
    required this.name,
    required this.questions,
    required this.subjectIds,
  });
  final LocalizedText name;
  final int questions;
  final List<String> subjectIds;
}

/// How a full mock is assembled (same pattern as the real paper).
class MockBlueprint {
  const MockBlueprint({
    required this.name,
    required this.durationMinutes,
    required this.marksPerQuestion,
    required this.negativeMark,
    required this.sections,
    this.mix = const {
      Difficulty.easy: 25,
      Difficulty.medium: 45,
      Difficulty.hard: 30,
    },
  });

  factory MockBlueprint.fromMap(Map<String, Object?> m, String ctx) {
    final sections = [
      for (final (i, s) in _list(m['sections']).indexed)
        MockSectionSpec(
          name: _text(s['name'], '$ctx.sections[$i].name'),
          questions: _num(
            s['questions'],
            '$ctx.sections[$i].questions',
            min: 1,
            max: 300,
          ),
          subjectIds: [
            for (final id in (s['subjectIds'] as List? ?? const []))
              if (id is String) id,
          ],
        ),
    ];
    if (sections.isEmpty) throw FormatException('$ctx has no sections');
    final mixRaw = m['difficulty'];
    final mix = <Difficulty, int>{
      for (final d in Difficulty.values)
        d: mixRaw is Map && mixRaw[d.name] is num
            ? (mixRaw[d.name] as num).toInt()
            : const {'easy': 25, 'medium': 45, 'hard': 30}[d.name]!,
    };
    return MockBlueprint(
      name: _text(m['name'], '$ctx.name'),
      durationMinutes: _num(
        m['durationMinutes'],
        '$ctx.durationMinutes',
        min: 1,
        max: 300,
      ),
      marksPerQuestion: _dbl(
        m['marksPerQuestion'],
        '$ctx.marksPerQuestion',
        fallback: 1,
      ),
      negativeMark: _dbl(m['negativeMark'], '$ctx.negativeMark'),
      sections: sections,
      mix: mix,
    );
  }

  final LocalizedText name;
  final int durationMinutes;
  final double marksPerQuestion;

  /// Marks taken off per wrong answer (0 = none).
  final double negativeMark;
  final List<MockSectionSpec> sections;

  /// Share (in %) of easy / medium / hard questions per section.
  final Map<Difficulty, int> mix;

  int get questionCount => sections.fold(0, (n, s) => n + s.questions);
  double get maxScore => questionCount * marksPerQuestion;
}

class ExamGuide {
  const ExamGuide({
    required this.examId,
    required this.overview,
    required this.eligibility,
    required this.stages,
    required this.papers,
    required this.focus,
    this.mock,
    this.sources = const [],
    this.officialSourceFound = false,
  });

  factory ExamGuide.fromMap(String examId, Map<String, Object?> m) {
    final ctx = 'examGuides/$examId';
    return ExamGuide(
      examId: examId,
      overview: _optText(m['overview'], '$ctx.overview'),
      eligibility: [
        for (final (i, f) in _list(m['eligibility']).indexed)
          GuideFact(
            _text(f['label'], '$ctx.eligibility[$i].label'),
            _text(f['value'], '$ctx.eligibility[$i].value'),
          ),
      ],
      stages: [
        for (final (i, f) in _list(m['stages']).indexed)
          GuideFact(
            _text(f['name'], '$ctx.stages[$i].name'),
            _text(f['detail'], '$ctx.stages[$i].detail'),
          ),
      ],
      papers: [
        for (final (i, p) in _list(m['papers']).indexed)
          ExamPaper(
            name: _text(p['name'], '$ctx.papers[$i].name'),
            durationMinutes: _num(
              p['durationMinutes'],
              '$ctx.papers[$i].durationMinutes',
            ),
            totalMarks: _num(p['totalMarks'], '$ctx.papers[$i].totalMarks'),
            negative: _optText(p['negative'], '$ctx.papers[$i].negative'),
            note: _optText(p['note'], '$ctx.papers[$i].note'),
            sections: [
              for (final (j, s) in _list(p['sections']).indexed)
                PaperSection(
                  name: _text(s['name'], '$ctx.papers[$i].sections[$j].name'),
                  questions: _num(s['questions'], '$ctx.papers[$i].q'),
                  marks: _num(s['marks'], '$ctx.papers[$i].marks'),
                ),
            ],
          ),
      ],
      focus: {
        for (final f in _list(m['focus']))
          if (f['subjectId'] is String && _optText(f['note'], ctx) != null)
            f['subjectId'] as String: _optText(f['note'], ctx)!,
      },
      mock: m['mock'] is Map
          ? MockBlueprint.fromMap(
              (m['mock'] as Map).cast<String, Object?>(),
              '$ctx.mock',
            )
          : null,
      sources: [
        for (final s in (m['sources'] as List? ?? const []))
          if (s is String) s,
      ],
      officialSourceFound: m['officialSourceFound'] == true,
    );
  }

  final String examId;
  final LocalizedText? overview;
  final List<GuideFact> eligibility;
  final List<GuideFact> stages;
  final List<ExamPaper> papers;

  /// Per syllabus subject: where its questions come from / weightage.
  final Map<String, LocalizedText> focus;
  final MockBlueprint? mock;
  final List<String> sources;
  final bool officialSourceFound;
}
