import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:exam_core/exam_core.dart';

/// The signed-in user's practice history: users/{uid}/attempts.
abstract interface class AttemptRepository {
  Future<void> save(String uid, Attempt attempt);

  /// Most recent first.
  Stream<List<Attempt>> watchRecent(String uid, {int limit = 20});
}

DateTime _toDate(Object? v) => switch (v) {
  Timestamp t => t.toDate(),
  DateTime d => d,
  // Pending server timestamp in a local snapshot.
  _ => DateTime.now(),
};

class FirestoreAttemptRepository implements AttemptRepository {
  FirestoreAttemptRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('attempts');

  /// Must match the users/{uid}/attempts rule's field list.
  static Map<String, Object?> toMap(Attempt a) => {
    'setId': a.setId,
    'setVersion': a.setVersion,
    'examId': a.examId,
    'subjectId': a.subjectId,
    'topicId': a.topicId,
    'title': a.title,
    'answers': a.answers,
    'correct': a.correct,
    'wrong': a.wrong,
    'skipped': a.skipped,
    'startedAt': Timestamp.fromDate(a.startedAt),
    'finishedAt': FieldValue.serverTimestamp(),
  };

  @override
  Future<void> save(String uid, Attempt attempt) =>
      _col(uid).add(toMap(attempt));

  @override
  Stream<List<Attempt>> watchRecent(String uid, {int limit = 20}) => _col(uid)
      .orderBy('finishedAt', descending: true)
      .limit(limit)
      .snapshots()
      .map(
        (s) => [
          for (final d in s.docs)
            Attempt.fromMap(d.id, d.data(), toDate: _toDate),
        ],
      );
}

class UnavailableAttemptRepository implements AttemptRepository {
  const UnavailableAttemptRepository();

  @override
  Future<void> save(String uid, Attempt attempt) async =>
      throw StateError('Server not configured');

  @override
  Stream<List<Attempt>> watchRecent(String uid, {int limit = 20}) =>
      Stream.value(const []);
}
