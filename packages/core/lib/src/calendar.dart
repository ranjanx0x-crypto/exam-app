/// Exam calendar (examCalendar/{examId}): key dates of the current cycle,
/// each with an official source link, gathered by the daily content run.
library;

import 'models.dart';

enum ExamEventType { notification, lastDate, exam, admitCard, result }

class ExamEvent {
  const ExamEvent({
    required this.examId,
    required this.examName,
    required this.type,
    required this.date,
    required this.title,
    required this.sourceUrl,
    this.brief,
    this.pdfUrl,
    this.applyUrl,
  });

  final String examId;
  final LocalizedText examName;
  final ExamEventType type;

  /// Calendar day (local midnight).
  final DateTime date;
  final LocalizedText title;
  final String sourceUrl;

  /// Short summary shown in the app (who can apply, dates, pattern).
  final LocalizedText? brief;

  /// Official notification PDF, opened inside the app.
  final String? pdfUrl;

  /// Official page where the student applies; null when not open.
  final String? applyUrl;

  /// Whole days from [today] to the event (negative = past).
  int daysFrom(DateTime today) =>
      date.difference(DateTime(today.year, today.month, today.day)).inDays;
}

String? _https(Object? v) =>
    v is String && RegExp(r'^https://[^\s]+$').hasMatch(v) ? v : null;

LocalizedText? _brief(Object? raw) {
  if (raw == null) return null;
  try {
    return LocalizedText.parse(raw, 'brief');
  } on FormatException {
    return null;
  }
}

/// Parses one calendar doc; events without a valid day, type, title or an
/// https source are skipped (never shown without a source).
List<ExamEvent> eventsFrom(String examId, Map<String, Object?> m) {
  LocalizedText name;
  try {
    name = LocalizedText.parse(m['examName'], 'examName');
  } on FormatException {
    name = LocalizedText({'en': examId});
  }
  final out = <ExamEvent>[];
  for (final raw in (m['events'] as List? ?? const [])) {
    if (raw is! Map) continue;
    final type = ExamEventType.values
        .where((t) => t.name == raw['type'])
        .firstOrNull;
    final d = raw['date'];
    final url = raw['sourceUrl'];
    if (type == null || d is! String || url is! String) continue;
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(d)) continue;
    if (!url.startsWith('https://')) continue;
    final p = d.split('-').map(int.parse).toList();
    try {
      out.add(
        ExamEvent(
          examId: examId,
          examName: name,
          type: type,
          date: DateTime(p[0], p[1], p[2]),
          title: LocalizedText.parse(raw['title'], 'title'),
          sourceUrl: url,
          brief: _brief(raw['brief']),
          pdfUrl: _https(raw['pdfUrl']),
          applyUrl: _https(raw['applyUrl']),
        ),
      );
    } on FormatException {
      continue;
    }
  }
  return out;
}

/// Upcoming events first (soonest first), then recent past ones (newest
/// first, at most [pastDays] old).
List<ExamEvent> calendarView(
  Iterable<ExamEvent> events,
  DateTime today, {
  int pastDays = 60,
}) {
  final up = [
    for (final e in events)
      if (e.daysFrom(today) >= 0) e,
  ]..sort((a, b) => a.date.compareTo(b.date));
  final past = [
    for (final e in events)
      if (e.daysFrom(today) < 0 && e.daysFrom(today) >= -pastDays) e,
  ]..sort((a, b) => b.date.compareTo(a.date));
  return [...up, ...past];
}
