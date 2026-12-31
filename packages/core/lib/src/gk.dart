/// GK & current affairs: gkDaily/{YYYY-MM-DD} (one doc a day, filled by the
/// daily run) and gkLibrary/{id} (chapters of the Odisha GK book).
library;

import 'models.dart';

enum NewsArea { odisha, india, world, economy, science, sports, awards }

class NewsItem {
  const NewsItem({
    required this.area,
    required this.title,
    required this.text,
    required this.source,
  });

  final NewsArea area;
  final LocalizedText title;
  final LocalizedText text;

  /// Name of the publisher the fact was checked with, e.g. "PIB".
  final String source;
}

class GkFact {
  const GkFact({required this.title, required this.text});
  final LocalizedText title;
  final LocalizedText text;
}

/// Everything published for one day.
class GkDay {
  const GkDay({
    required this.date,
    this.news = const [],
    this.facts = const [],
    this.quizIds = const {},
  });

  /// Bad items are skipped; null when the day itself is invalid.
  static GkDay? tryParse(Map<String, Object?> m) {
    final d = m['date'];
    if (d is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(d)) {
      return null;
    }
    final p = d.split('-').map(int.parse).toList();
    final news = <NewsItem>[];
    for (final raw in _maps(m['news'])) {
      final area = NewsArea.values
          .where((a) => a.name == raw['area'])
          .firstOrNull;
      final source = raw['source'];
      if (area == null || source is! String || source.isEmpty) continue;
      try {
        news.add(
          NewsItem(
            area: area,
            title: LocalizedText.parse(raw['title'], 'title'),
            text: LocalizedText.parse(raw['text'], 'text'),
            source: source,
          ),
        );
      } on FormatException {
        continue;
      }
    }
    final facts = <GkFact>[];
    for (final raw in _maps(m['facts'])) {
      try {
        facts.add(
          GkFact(
            title: LocalizedText.parse(raw['title'], 'title'),
            text: LocalizedText.parse(raw['text'], 'text'),
          ),
        );
      } on FormatException {
        continue;
      }
    }
    final quiz = m['quiz'];
    return GkDay(
      date: DateTime(p[0], p[1], p[2]),
      news: news,
      facts: facts,
      quizIds: {
        if (quiz is Map)
          for (final e in quiz.entries)
            if (e.key is String && e.value is String)
              e.key as String: e.value as String,
      },
    );
  }

  final DateTime date;
  final List<NewsItem> news;
  final List<GkFact> facts;

  /// Question set id per language.
  final Map<String, String> quizIds;

  String? quizFor(String lang) => quizIds[lang] ?? quizIds['en'];
}

Iterable<Map<Object?, Object?>> _maps(Object? raw) =>
    raw is List ? raw.whereType<Map<Object?, Object?>>() : const [];

/// One chapter of the Odisha GK book; the body has "# Page" lines like a lesson.
class GkChapter {
  const GkChapter({
    required this.id,
    required this.order,
    required this.title,
    required this.body,
  });

  static GkChapter? tryParse(String id, Map<String, Object?> m) {
    try {
      return GkChapter(
        id: id,
        order: (m['order'] as num?)?.toInt() ?? 0,
        title: LocalizedText.parse(m['title'], 'title'),
        body: LocalizedText.parse(m['body'], 'body'),
      );
    } on FormatException {
      return null;
    }
  }

  final String id;
  final int order;
  final LocalizedText title;
  final LocalizedText body;
}
