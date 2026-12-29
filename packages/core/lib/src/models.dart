/// Content models. Field names match the Firestore schema in
/// docs/CONTENT_SCHEMA.md and firebase/firestore.rules.
library;

/// Text in several languages, e.g. {'en': 'History', 'hi': 'इतिहास'}.
class LocalizedText {
  const LocalizedText(this.values);

  factory LocalizedText.parse(Object? raw, String field) {
    if (raw is String) return LocalizedText({'en': raw});
    if (raw is Map) {
      final m = <String, String>{
        for (final e in raw.entries)
          if (e.key is String &&
              e.value is String &&
              (e.value as String).isNotEmpty)
            e.key as String: e.value as String,
      };
      if (m.isNotEmpty) return LocalizedText(m);
    }
    throw FormatException('$field must be a non-empty string or language map');
  }

  final Map<String, String> values;

  /// Requested language, else English, else any available.
  String resolve(String languageCode) =>
      values[languageCode] ?? values['en'] ?? values.values.first;

  /// Non-empty entries only.
  Map<String, String> toMap() => {
    for (final e in values.entries)
      if (e.value.trim().isNotEmpty) e.key: e.value.trim(),
  };

  bool get isEmpty => toMap().isEmpty;
}

/// Exam groups chosen by the owner (docs/DECISIONS.md). Stored by [id].
enum ExamCategory {
  odishaState('odisha_state'),
  centralGovt('central_govt'),
  entrance('entrance'),
  schoolBoard('school_board'),
  other('other');

  const ExamCategory(this.id);
  final String id;

  static ExamCategory parse(Object? raw) =>
      values.firstWhere((c) => c.id == raw, orElse: () => ExamCategory.other);
}

/// Question difficulty. Older questions without a tag count as [medium].
enum Difficulty {
  easy,
  medium,
  hard;

  static Difficulty parse(Object? raw) =>
      values.firstWhere((d) => d.name == raw, orElse: () => Difficulty.medium);
}

/// Ids are used in Firestore paths and URLs.
final _idPattern = RegExp(r'^[a-z0-9][a-z0-9_-]{0,63}$');
bool isValidId(String id) => _idPattern.hasMatch(id);

T _req<T>(Map<String, Object?> m, String key, String ctx) {
  final v = m[key];
  if (v is T) return v;
  throw FormatException('$ctx: "$key" missing or wrong type');
}

int _int(Map<String, Object?> m, String key, String ctx, {int? fallback}) {
  final v = m[key];
  if (v is int) return v;
  if (v is num && v == v.roundToDouble()) return v.toInt();
  if (v == null && fallback != null) return fallback;
  throw FormatException('$ctx: "$key" must be an integer');
}

List<Map<String, Object?>> _maps(Object? raw, String ctx) {
  if (raw == null) return const [];
  if (raw is! List) throw FormatException('$ctx must be a list');
  return [
    for (final e in raw)
      if (e is Map)
        e.cast<String, Object?>()
      else
        throw FormatException('$ctx item must be a map'),
  ];
}

class Exam {
  const Exam({
    required this.id,
    required this.name,
    required this.description,
    required this.order,
    this.category = ExamCategory.other,
    this.published = false,
  });

  factory Exam.fromMap(String id, Map<String, Object?> m) {
    final ctx = 'exams/$id';
    return Exam(
      id: id,
      name: LocalizedText.parse(m['name'], '$ctx.name'),
      description: m['description'] == null
          ? const LocalizedText({'en': ''})
          : _optionalText(m['description']),
      order: _int(m, 'order', ctx, fallback: 0),
      category: ExamCategory.parse(m['category']),
      published: m['published'] == true,
    );
  }

  final String id;
  final LocalizedText name;
  final LocalizedText description;
  final int order;
  final ExamCategory category;
  final bool published;

  Map<String, Object?> toMap() => {
    'name': name.toMap(),
    'description': description.toMap(),
    'order': order,
    'category': category.id,
    'published': published,
  };
}

LocalizedText _optionalText(Object? raw) {
  if (raw is Map && raw.values.every((v) => v is! String || v.isEmpty)) {
    return const LocalizedText({'en': ''});
  }
  if (raw is String && raw.isEmpty) return const LocalizedText({'en': ''});
  return LocalizedText.parse(raw, 'description');
}

/// Lightweight listing of a question set, stored inside its topic so the
/// exam screen needs no extra reads.
class SetSummary {
  const SetSummary({
    required this.id,
    required this.title,
    required this.questionCount,
    required this.premium,
    this.level,
  });

  factory SetSummary.fromMap(Map<String, Object?> m, String ctx) => SetSummary(
    id: _req<String>(m, 'id', ctx),
    title: LocalizedText.parse(m['title'], '$ctx.title'),
    questionCount: _int(m, 'questionCount', ctx),
    premium: m['premium'] == true,
    level: m['level'] is String ? Difficulty.parse(m['level']) : null,
  );

  final String id;
  final LocalizedText title;
  final int questionCount;
  final bool premium;

  /// Main difficulty of the set; null for older, untagged sets.
  final Difficulty? level;

  /// Language from the id pattern `exam--topic--<lang>-<n>`, if any.
  String? get language =>
      RegExp(r'--([a-z]{2,3})-\d+$').firstMatch(id)?.group(1);

  Map<String, Object?> toMap() => {
    'id': id,
    'title': title.toMap(),
    'questionCount': questionCount,
    'premium': premium,
    if (level != null) 'level': level!.name,
  };
}

class Topic {
  const Topic({
    required this.id,
    required this.name,
    required this.sets,
    this.lessonPages = 0,
  });

  factory Topic.fromMap(Map<String, Object?> m, String ctx) {
    final id = _req<String>(m, 'id', ctx);
    final c = '$ctx.topics[$id]';
    return Topic(
      id: id,
      name: LocalizedText.parse(m['name'], '$c.name'),
      sets: [
        for (final s in _maps(m['sets'], '$c.sets'))
          SetSummary.fromMap(s, '$c.sets'),
      ],
      lessonPages: switch (m['lessonPages']) {
        final num n when n > 0 => n.toInt(),
        _ => 0,
      },
    );
  }

  final String id;
  final LocalizedText name;
  final List<SetSummary> sets;

  /// Pages of the full lesson, all finished chapters together; 0 while the
  /// topic only has short notes. Kept up to date by pipeline/src/lessons.js.
  final int lessonPages;
  bool get hasFullLesson => lessonPages > 0;

  Topic copyWith({LocalizedText? name, List<SetSummary>? sets}) => Topic(
    id: id,
    name: name ?? this.name,
    sets: sets ?? this.sets,
    lessonPages: lessonPages,
  );

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name.toMap(),
    'sets': [for (final s in sets) s.toMap()],
    if (lessonPages > 0) 'lessonPages': lessonPages,
  };
}

class Subject {
  const Subject({
    required this.id,
    required this.name,
    required this.order,
    required this.topics,
  });

  factory Subject.fromMap(String id, Map<String, Object?> m) {
    final ctx = 'subjects/$id';
    return Subject(
      id: id,
      name: LocalizedText.parse(m['name'], '$ctx.name'),
      order: _int(m, 'order', ctx, fallback: 0),
      topics: [
        for (final t in _maps(m['topics'], '$ctx.topics'))
          Topic.fromMap(t, ctx),
      ],
    );
  }

  final String id;
  final LocalizedText name;
  final int order;
  final List<Topic> topics;

  Subject copyWith({LocalizedText? name, int? order, List<Topic>? topics}) =>
      Subject(
        id: id,
        name: name ?? this.name,
        order: order ?? this.order,
        topics: topics ?? this.topics,
      );

  /// Inserts or replaces [summary] in topic [topicId]; removes it from any
  /// other topic. Throws if the topic does not exist.
  Subject withSetSummary(String topicId, SetSummary summary) {
    if (!topics.any((t) => t.id == topicId)) {
      throw ArgumentError.value(topicId, 'topicId', 'no such topic');
    }
    return copyWith(
      topics: [
        for (final t in topics)
          t.copyWith(
            sets: [
              for (final s in t.sets)
                if (s.id != summary.id) s,
              if (t.id == topicId) summary,
            ],
          ),
      ],
    );
  }

  Map<String, Object?> toMap() => {
    'name': name.toMap(),
    'order': order,
    'topics': [for (final t in topics) t.toMap()],
  };
}

class Question {
  const Question({
    required this.id,
    required this.text,
    required this.options,
    required this.correctIndex,
    this.explanation = '',
    this.difficulty = Difficulty.medium,
  });

  factory Question.fromMap(Map<String, Object?> m, String ctx) {
    final id = _req<String>(m, 'id', ctx);
    final c = '$ctx.questions[$id]';
    final text = _req<String>(m, 'text', c).trim();
    final rawOptions = m['options'];
    if (rawOptions is! List ||
        rawOptions.any((o) => o is! String || o.trim().isEmpty)) {
      throw FormatException('$c.options must be a list of non-empty strings');
    }
    final options = [for (final o in rawOptions) (o as String).trim()];
    final correct = _int(m, 'correctIndex', c);
    if (text.isEmpty) throw FormatException('$c.text is empty');
    if (options.length < 2 || options.length > 6) {
      throw FormatException('$c needs 2-6 options');
    }
    if (options.toSet().length != options.length) {
      throw FormatException('$c has duplicate options');
    }
    if (correct < 0 || correct >= options.length) {
      throw FormatException('$c.correctIndex out of range');
    }
    final explanation = m['explanation'];
    return Question(
      id: id,
      text: text,
      options: options,
      correctIndex: correct,
      explanation: explanation is String ? explanation.trim() : '',
      difficulty: Difficulty.parse(m['difficulty']),
    );
  }

  final String id;
  final String text;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final Difficulty difficulty;

  Map<String, Object?> toMap() => {
    'id': id,
    'text': text,
    'options': options,
    'correctIndex': correctIndex,
    if (explanation.isNotEmpty) 'explanation': explanation,
    'difficulty': difficulty.name,
  };
}

/// A published batch of questions (one Firestore read per quiz).
class QuestionSet {
  const QuestionSet({
    required this.id,
    required this.examId,
    required this.subjectId,
    required this.topicId,
    required this.title,
    required this.language,
    required this.version,
    required this.premium,
    required this.questions,
    this.published = false,
  });

  factory QuestionSet.fromMap(String id, Map<String, Object?> m) {
    final ctx = 'questionSets/$id';
    final questions = [
      for (final q in _maps(m['questions'], '$ctx.questions'))
        Question.fromMap(q, ctx),
    ];
    if (questions.isEmpty) throw FormatException('$ctx has no questions');
    if (questions.map((q) => q.id).toSet().length != questions.length) {
      throw FormatException('$ctx has duplicate question ids');
    }
    return QuestionSet(
      id: id,
      examId: _req<String>(m, 'examId', ctx),
      subjectId: _req<String>(m, 'subjectId', ctx),
      topicId: _req<String>(m, 'topicId', ctx),
      title: LocalizedText.parse(m['title'], '$ctx.title'),
      language: _req<String>(m, 'language', ctx),
      version: _int(m, 'version', ctx, fallback: 1),
      premium: m['premium'] == true,
      published: m['published'] == true,
      questions: questions,
    );
  }

  final String id;
  final String examId;
  final String subjectId;
  final String topicId;
  final LocalizedText title;
  final String language;
  final int version;
  final bool premium;
  final bool published;
  final List<Question> questions;

  /// Same set with questions ordered easy -> medium -> hard (stable).
  QuestionSet easyToHard() {
    final sorted = [...questions];
    final pos = {for (var i = 0; i < questions.length; i++) questions[i]: i};
    sorted.sort((a, b) {
      final c = a.difficulty.index.compareTo(b.difficulty.index);
      return c != 0 ? c : pos[a]!.compareTo(pos[b]!);
    });
    return QuestionSet(
      id: id,
      examId: examId,
      subjectId: subjectId,
      topicId: topicId,
      title: title,
      language: language,
      version: version,
      premium: premium,
      published: published,
      questions: sorted,
    );
  }

  SetSummary get summary => SetSummary(
    id: id,
    title: title,
    questionCount: questions.length,
    premium: premium,
  );

  Map<String, Object?> toMap() => {
    'examId': examId,
    'subjectId': subjectId,
    'topicId': topicId,
    'title': title.toMap(),
    'language': language,
    'version': version,
    'premium': premium,
    'published': published,
    'questions': [for (final q in questions) q.toMap()],
  };
}

/// A finished practice attempt, stored in users/{uid}/attempts.
class Attempt {
  const Attempt({
    this.id,
    required this.setId,
    required this.setVersion,
    required this.examId,
    required this.subjectId,
    required this.topicId,
    required this.title,
    required this.answers,
    required this.correct,
    required this.wrong,
    required this.skipped,
    required this.startedAt,
    this.finishedAt,
  });

  factory Attempt.fromMap(
    String id,
    Map<String, Object?> m, {
    required DateTime Function(Object?) toDate,
  }) {
    final ctx = 'attempts/$id';
    return Attempt(
      id: id,
      setId: _req<String>(m, 'setId', ctx),
      setVersion: _int(m, 'setVersion', ctx),
      examId: _req<String>(m, 'examId', ctx),
      subjectId: _req<String>(m, 'subjectId', ctx),
      topicId: _req<String>(m, 'topicId', ctx),
      title: _req<String>(m, 'title', ctx),
      answers: [
        for (final a in _req<List>(m, 'answers', ctx)) (a as num).toInt(),
      ],
      correct: _int(m, 'correct', ctx),
      wrong: _int(m, 'wrong', ctx),
      skipped: _int(m, 'skipped', ctx),
      startedAt: toDate(m['startedAt']),
      finishedAt: m['finishedAt'] == null ? null : toDate(m['finishedAt']),
    );
  }

  final String? id;
  final String setId;
  final int setVersion;
  final String examId;
  final String subjectId;
  final String topicId;

  /// Set title in the language used, kept for history display.
  final String title;

  /// Chosen option index per question, -1 = skipped.
  final List<int> answers;
  final int correct;
  final int wrong;
  final int skipped;
  final DateTime startedAt;
  final DateTime? finishedAt;

  int get total => answers.length;
  double get accuracy => total == 0 ? 0 : correct / total;
}
