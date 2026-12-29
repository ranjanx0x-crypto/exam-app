import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:exam_core/exam_core.dart';

/// One section of a saved full test. [name] is the English name.
typedef SavedSection = ({String name, Tally tally});

/// A saved mock result, for the history list and the analysis.
class MockHistoryEntry {
  const MockHistoryEntry({
    required this.id,
    required this.examId,
    required this.title,
    required this.score,
    required this.maxScore,
    required this.correct,
    required this.wrong,
    required this.skipped,
    this.finishedAt,
    this.sections = const [],
    this.topics,
    this.questionKeys = const [],
    this.answers = const [],
  });

  /// Reads a users/{uid}/mockAttempts document.
  factory MockHistoryEntry.fromMap(String id, Map<String, Object?> m) {
    int count(Map<Object?, Object?> x, String k) =>
        (x[k] as num?)?.toInt() ?? 0;
    Tally tally(Map<Object?, Object?> x) => Tally(
      correct: count(x, 'correct'),
      wrong: count(x, 'wrong'),
      skipped: count(x, 'skipped'),
    );
    List<Map<Object?, Object?>> maps(Object? v) => [
      if (v is List)
        for (final x in v)
          if (x is Map) x,
    ];
    final sections = maps(m['sections']);
    final all = tally(m);
    final finished = m['finishedAt'];
    return MockHistoryEntry(
      id: id,
      examId: m['examId'] as String? ?? '',
      title: m['title'] as String? ?? '',
      score: (m['score'] as num?)?.toDouble() ?? 0,
      maxScore: (m['maxScore'] as num?)?.toDouble() ?? 0,
      correct: all.correct,
      wrong: all.wrong,
      skipped: all.skipped,
      finishedAt: finished is Timestamp ? finished.toDate() : null,
      sections: [
        for (final s in sections)
          (name: s['name'] as String? ?? '', tally: tally(s)),
      ],
      // Tests saved before 0.2.3 have no topics.
      topics: sections.any((s) => s['topics'] is List)
          ? sumTallies([
              for (final s in sections)
                for (final t in maps(s['topics']))
                  {
                    (
                      subjectId: t['subjectId'] as String? ?? '',
                      topicId: t['topicId'] as String? ?? '',
                    ): tally(
                      t,
                    ),
                  },
            ])
          : null,
      questionKeys: [
        for (final k in m['questionKeys'] as List? ?? const []) '$k',
      ],
      answers: [
        for (final a in m['answers'] as List? ?? const [])
          a is num ? a.toInt() : -1,
      ],
    );
  }

  final String id;
  final String examId;
  final String title;
  final double score;
  final double maxScore;
  final int correct;
  final int wrong;
  final int skipped;
  final DateTime? finishedAt;
  final List<SavedSection> sections;

  /// Results per topic; null when the test was saved without them.
  final TopicTallies? topics;
  final List<String> questionKeys;
  final List<int> answers;
}

/// Mock tests of the signed-in user: users/{uid}/mockAttempts and the
/// per-exam list of questions already served (users/{uid}/seenQuestions).
abstract interface class MockRepository {
  Future<Set<String>> getSeen(String uid, String examId);

  /// Saves the attempt and adds its questions to the seen list, together.
  Future<void> save(
    String uid, {
    required String examId,
    required String title,
    required String language,
    required MockSession session,
  });

  /// Latest full tests of every exam, newest first.
  Stream<List<MockHistoryEntry>> watchRecent(String uid);
}

/// Must match the users/{uid}/mockAttempts rule.
Map<String, Object?> mockAttemptMap({
  required String examId,
  required String title,
  required String language,
  required MockSession session,
}) {
  final r = session.result!;
  final paper = session.paper;
  // Results leave out empty sections; keep the same order here.
  final sectionItems = [
    for (var s = 0; s < paper.blueprint.sections.length; s++)
      if (paper.sectionItems(s) case final items when items.isNotEmpty) items,
  ];
  return {
    'examId': examId,
    'title': title,
    'language': language,
    'questionKeys': [for (final i in session.paper.items) i.source.key],
    'answers': r.answers,
    'correct': r.correct,
    'wrong': r.wrong,
    'skipped': r.skipped,
    'score': r.score,
    'maxScore': r.maxScore,
    'sections': [
      for (final (i, s) in r.sections.indexed)
        {
          'name': s.name.resolve('en'),
          'correct': s.correct,
          'wrong': s.wrong,
          'skipped': s.skipped,
          'score': s.score,
          'topics': [
            for (final MapEntry(:key, value: t) in topicTallies(
              [for (final q in sectionItems[i]) paper.items[q].source],
              [for (final q in sectionItems[i]) r.answers[q]],
            ).entries)
              {
                'subjectId': key.subjectId,
                'topicId': key.topicId,
                'correct': t.correct,
                'wrong': t.wrong,
                'skipped': t.skipped,
              },
          ],
        },
    ],
    'durationSeconds': session.paper.durationSeconds,
    'timeTakenSeconds': r.timeTakenSeconds,
    'autoSubmitted': r.autoSubmitted,
    'startedAt': Timestamp.fromDate(session.startedAt),
    'finishedAt': FieldValue.serverTimestamp(),
  };
}

class FirestoreMockRepository implements MockRepository {
  FirestoreMockRepository(this._db);
  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _seen(String uid, String examId) =>
      _db.collection('users').doc(uid).collection('seenQuestions').doc(examId);

  @override
  Future<Set<String>> getSeen(String uid, String examId) async {
    final d = await _seen(uid, examId).get();
    final ids = d.data()?['ids'];
    return {
      if (ids is List)
        for (final i in ids)
          if (i is String) i,
    };
  }

  @override
  Future<void> save(
    String uid, {
    required String examId,
    required String title,
    required String language,
    required MockSession session,
  }) async {
    final batch = _db.batch();
    batch.set(
      _db.collection('users').doc(uid).collection('mockAttempts').doc(),
      mockAttemptMap(
        examId: examId,
        title: title,
        language: language,
        session: session,
      ),
    );
    batch.set(_seen(uid, examId), {
      'ids': FieldValue.arrayUnion([
        for (final i in session.paper.items) i.source.key,
      ]),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await batch.commit();
  }

  @override
  Stream<List<MockHistoryEntry>> watchRecent(String uid) => _db
      .collection('users')
      .doc(uid)
      .collection('mockAttempts')
      .orderBy('finishedAt', descending: true)
      .limit(30)
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs) MockHistoryEntry.fromMap(d.id, d.data()),
        ],
      );
}

class UnavailableMockRepository implements MockRepository {
  const UnavailableMockRepository();

  @override
  Future<Set<String>> getSeen(String uid, String examId) async => {};

  @override
  Future<void> save(
    String uid, {
    required String examId,
    required String title,
    required String language,
    required MockSession session,
  }) async => throw StateError('Server not configured');

  @override
  Stream<List<MockHistoryEntry>> watchRecent(String uid) =>
      Stream.value(const []);
}
