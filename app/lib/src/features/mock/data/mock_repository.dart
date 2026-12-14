import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:exam_core/exam_core.dart';

/// A saved mock result, for the history list.
class MockHistoryEntry {
  const MockHistoryEntry({
    required this.title,
    required this.score,
    required this.maxScore,
    required this.correct,
    required this.wrong,
    required this.skipped,
    this.finishedAt,
  });
  final String title;
  final double score;
  final double maxScore;
  final int correct;
  final int wrong;
  final int skipped;
  final DateTime? finishedAt;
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

  Stream<List<MockHistoryEntry>> watchRecent(String uid, String examId);
}

/// Must match the users/{uid}/mockAttempts rule.
Map<String, Object?> mockAttemptMap({
  required String examId,
  required String title,
  required String language,
  required MockSession session,
}) {
  final r = session.result!;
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
      for (final s in r.sections)
        {
          'name': s.name.resolve('en'),
          'correct': s.correct,
          'wrong': s.wrong,
          'skipped': s.skipped,
          'score': s.score,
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
  Stream<List<MockHistoryEntry>> watchRecent(String uid, String examId) => _db
      .collection('users')
      .doc(uid)
      .collection('mockAttempts')
      // No composite index on the free plan: filter the exam on device.
      .orderBy('finishedAt', descending: true)
      .limit(30)
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs)
            if (d.data()['examId'] == examId)
              MockHistoryEntry(
                title: d.data()['title'] as String? ?? '',
                score: (d.data()['score'] as num?)?.toDouble() ?? 0,
                maxScore: (d.data()['maxScore'] as num?)?.toDouble() ?? 0,
                correct: (d.data()['correct'] as num?)?.toInt() ?? 0,
                wrong: (d.data()['wrong'] as num?)?.toInt() ?? 0,
                skipped: (d.data()['skipped'] as num?)?.toInt() ?? 0,
                finishedAt: (d.data()['finishedAt'] as Timestamp?)?.toDate(),
              ),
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
  Stream<List<MockHistoryEntry>> watchRecent(String uid, String examId) =>
      Stream.value(const []);
}
