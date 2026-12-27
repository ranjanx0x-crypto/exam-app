/// Study notes, per-topic progress and the daily study plan (spec v2 §3–4).
library;

import 'models.dart';

/// Id of a topic's notes doc and of its progress doc. Same rule in
/// pipeline/src/apply.js (noteId) and firebase/firestore.rules.
String topicKey(String examId, String subjectId, String topicId) =>
    '$examId--$subjectId--$topicId';

/// `YYYY-MM-DD` in local time.
String dayString(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime _parseDay(String s) {
  final p = s.split('-').map(int.parse).toList();
  return DateTime.utc(p[0], p[1], p[2]);
}

/// Whole days from [from] to [to] (both `YYYY-MM-DD`).
int daysBetween(String from, String to) =>
    _parseDay(to).difference(_parseDay(from)).inDays;

/// AI-written study notes for one topic (notes/{examId--subjectId--topicId}).
class StudyNote {
  const StudyNote({
    required this.id,
    required this.examId,
    required this.subjectId,
    required this.topicId,
    required this.title,
    required this.body,
    required this.readMinutes,
    this.aiGenerated = false,
    this.chapters = const [],
  });

  factory StudyNote.fromMap(String id, Map<String, Object?> m) {
    final ctx = 'notes/$id';
    String str(String k) => m[k] is String
        ? m[k] as String
        : throw FormatException('$ctx: "$k" missing');
    final minutes = m['readMinutes'];
    return StudyNote(
      id: id,
      examId: str('examId'),
      subjectId: str('subjectId'),
      topicId: str('topicId'),
      title: LocalizedText.parse(m['title'], '$ctx.title'),
      body: LocalizedText.parse(m['body'], '$ctx.body'),
      readMinutes: minutes is num ? minutes.toInt() : 5,
      aiGenerated: m['aiGenerated'] == true,
      chapters: [
        if (m['chapters'] case final List<Object?> list)
          for (final c in list)
            if (c is Map && c['topicId'] is String)
              LessonChapter(
                topicId: c['topicId'] as String,
                title: LocalizedText.parse(c['title'], '$ctx.chapters.title'),
              ),
      ],
    );
  }

  final String id;
  final String examId;
  final String subjectId;
  final String topicId;
  final LocalizedText title;

  /// Markdown per language.
  final LocalizedText body;
  final int readMinutes;
  final bool aiGenerated;

  /// Chapters of a broad topic, in order. The first one is this note itself;
  /// the others are notes of their own, loaded by [LessonChapter.topicId].
  final List<LessonChapter> chapters;
}

class LessonChapter {
  const LessonChapter({required this.topicId, required this.title});
  final String topicId;
  final LocalizedText title;
}

/// The signed-in user's progress on one topic
/// (users/{uid}/topicProgress/{topicKey}).
class TopicProgress {
  const TopicProgress({
    required this.examId,
    required this.subjectId,
    required this.topicId,
    this.notesRead = false,
    this.bestPct,
    this.completedOn,
    this.markedWeak = false,
  });

  factory TopicProgress.fromMap(Map<String, Object?> m) => TopicProgress(
    examId: m['examId'] as String? ?? '',
    subjectId: m['subjectId'] as String? ?? '',
    topicId: m['topicId'] as String? ?? '',
    notesRead: m['notesRead'] == true,
    bestPct: (m['bestPct'] as num?)?.toInt(),
    completedOn: m['completedOn'] as String?,
    markedWeak: m['markedWeak'] == true,
  );

  final String examId;
  final String subjectId;
  final String topicId;
  final bool notesRead;

  /// Best topic-test score, 0–100; null until a test is taken.
  final int? bestPct;

  /// Day the topic's plan steps were finished (`YYYY-MM-DD`).
  final String? completedOn;

  String get key => topicKey(examId, subjectId, topicId);
  bool get completed => completedOn != null;

  /// The student marked this topic "I'm weak at this".
  final bool markedWeak;

  /// Tested and best score under 60%.
  bool get lowScore => bestPct != null && bestPct! < 60;

  /// Needs extra practice: marked by the student or detected from scores.
  bool get weak => markedWeak || lowScore;
}

/// One topic of a plan, with where it sits in the syllabus.
class PlanTopic {
  const PlanTopic({
    required this.examId,
    required this.subject,
    required this.topic,
    this.progress,
  });

  final String examId;
  final Subject subject;
  final Topic topic;
  final TopicProgress? progress;

  String get key => topicKey(examId, subject.id, topic.id);
  bool get done => progress?.completed ?? false;
  bool get notesRead => progress?.notesRead ?? false;
  bool get hasTest => topic.sets.any((s) => !s.premium);
}

class DailyPlan {
  const DailyPlan({
    required this.today,
    required this.totalTopics,
    required this.completedTopics,
    required this.weak,
  });

  /// Today's topics: those finished today first, then the next pending ones.
  final List<PlanTopic> today;
  final int totalTopics;
  final int completedTopics;

  /// Tested topics with a best score under 60%.
  final List<PlanTopic> weak;

  int get todayDone => today.where((t) => t.done).length;
  bool get todayComplete => today.isNotEmpty && todayDone == today.length;
  bool get syllabusComplete =>
      totalTopics > 0 && completedTopics == totalTopics;

  /// Share of the syllabus completed, 0–1.
  double get progress => totalTopics == 0 ? 0 : completedTopics / totalTopics;
}

/// 30 min → 1 topic a day, 60 → 2, 90 → 3.
int topicsPerDay(int? dailyMinutes) =>
    ((dailyMinutes ?? 30) / 30).round().clamp(1, 3);

/// Syllabus topics in study order: subjects take turns (topic 1 of each
/// subject, then topic 2, …) so a day mixes subjects.
List<(Subject, Topic)> studyOrder(List<Subject> subjects) {
  final sorted = [...subjects]..sort((a, b) => a.order.compareTo(b.order));
  final out = <(Subject, Topic)>[];
  final longest = sorted.fold(
    0,
    (n, s) => s.topics.length > n ? s.topics.length : n,
  );
  for (var i = 0; i < longest; i++) {
    for (final s in sorted) {
      if (i < s.topics.length) out.add((s, s.topics[i]));
    }
  }
  return out;
}

/// Today's plan for one exam. Missed days roll over: the plan always takes
/// the next topics not completed yet.
DailyPlan buildDailyPlan({
  required String examId,
  required List<Subject> subjects,
  required Map<String, TopicProgress> progress,
  required int perDay,
  required String today,
}) {
  final all = [
    for (final (s, t) in studyOrder(subjects))
      PlanTopic(
        examId: examId,
        subject: s,
        topic: t,
        progress: progress[topicKey(examId, s.id, t.id)],
      ),
  ];
  final doneToday = all.where((t) => t.progress?.completedOn == today).toList();
  final pending = all.where((t) => !t.done).take(perDay - doneToday.length);
  return DailyPlan(
    today: [...doneToday, ...pending],
    totalTopics: all.length,
    completedTopics: all.where((t) => t.done).length,
    weak: all.where((t) => t.progress?.weak ?? false).toList(),
  );
}

/// Streak shown today: kept only if the last study day was today or yesterday.
int currentStreak(int streakDays, String? lastStudyDate, String today) {
  if (lastStudyDate == null) return 0;
  final gap = daysBetween(lastStudyDate, today);
  return gap == 0 || gap == 1 ? streakDays : 0;
}

/// Streak after studying on [today]: (streakDays, lastStudyDate).
(int, String) bumpStreak(int streakDays, String? lastStudyDate, String today) {
  if (lastStudyDate == null) return (1, today);
  final gap = daysBetween(lastStudyDate, today);
  if (gap <= 0) return (streakDays < 1 ? 1 : streakDays, lastStudyDate);
  if (gap == 1) return (streakDays + 1, today);
  return (1, today);
}

/// One page of a lesson: a `# ` line starts a page and is its title.
class LessonPage {
  const LessonPage({required this.title, required this.body});
  final String? title;
  final String body;
}

/// Splits a lesson into pages. Older one-page lessons have no `# ` line.
List<LessonPage> lessonPages(String markdown) {
  final pages = <(String?, List<String>)>[];
  for (final line in markdown.replaceAll('\r', '').split('\n')) {
    if (line.startsWith('# ')) {
      pages.add((line.substring(2).trim(), []));
    } else {
      if (pages.isEmpty) pages.add((null, []));
      pages.last.$2.add(line);
    }
  }
  final out = [
    for (final (title, lines) in pages)
      if (title != null || lines.any((l) => l.trim().isNotEmpty))
        LessonPage(title: title, body: lines.join('\n').trim()),
  ];
  return out.isEmpty ? [const LessonPage(title: null, body: '')] : out;
}
