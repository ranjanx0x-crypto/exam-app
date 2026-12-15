import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:exam_core/exam_core.dart';

import '../../auth/data/user_profile_repository.dart';

/// Study notes (notes/{topicKey}) and the user's plan progress
/// (users/{uid}/topicProgress/{topicKey}). Field sets must match
/// firebase/firestore.rules.
abstract interface class StudyRepository {
  /// Null when no published notes exist for the topic.
  Future<StudyNote?> getNote(String examId, String subjectId, String topicId);

  /// All progress docs of the user, by topic key.
  Stream<Map<String, TopicProgress>> watchProgress(String uid);

  /// Marks the notes read; completes the topic when it has no test.
  Future<void> markNotesRead(
    String uid,
    PlanTopic topic, {
    required UserProfile profile,
    required String today,
  });

  /// Records a topic-test score (0–100) and completes the topic.
  Future<void> recordTest(
    String uid, {
    required String examId,
    required String subjectId,
    required String topicId,
    required int pct,
    required TopicProgress? previous,
    required UserProfile profile,
    required String today,
  });

  /// Student marks/unmarks the topic as weak (extra practice).
  Future<void> setWeak(
    String uid, {
    required String examId,
    required String subjectId,
    required String topicId,
    required bool weak,
  });
}

class FirestoreStudyRepository implements StudyRepository {
  FirestoreStudyRepository(this._db);

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _progress(String uid, String key) =>
      _db.collection('users').doc(uid).collection('topicProgress').doc(key);

  @override
  Future<StudyNote?> getNote(
    String examId,
    String subjectId,
    String topicId,
  ) async {
    final id = topicKey(examId, subjectId, topicId);
    try {
      final d = await _db.collection('notes').doc(id).get();
      final data = d.data();
      return data == null ? null : StudyNote.fromMap(id, data);
    } on FirebaseException catch (e) {
      // Missing or unpublished notes are not readable.
      if (e.code == 'permission-denied') return null;
      rethrow;
    }
  }

  @override
  Stream<Map<String, TopicProgress>> watchProgress(String uid) => _db
      .collection('users')
      .doc(uid)
      .collection('topicProgress')
      .snapshots()
      .map(
        (s) => {for (final d in s.docs) d.id: TopicProgress.fromMap(d.data())},
      );

  void _streak(WriteBatch b, String uid, UserProfile p, String today) {
    final (days, last) = bumpStreak(p.streakDays, p.lastStudyDate, today);
    if (days == p.streakDays && last == p.lastStudyDate) return;
    b.update(_db.collection('users').doc(uid), {
      'streakDays': days,
      'lastStudyDate': last,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> markNotesRead(
    String uid,
    PlanTopic topic, {
    required UserProfile profile,
    required String today,
  }) async {
    final b = _db.batch()
      ..set(_progress(uid, topic.key), {
        'examId': topic.examId,
        'subjectId': topic.subject.id,
        'topicId': topic.topic.id,
        'notesRead': true,
        if (!topic.hasTest && !topic.done) 'completedOn': today,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    _streak(b, uid, profile, today);
    await b.commit();
  }

  @override
  Future<void> recordTest(
    String uid, {
    required String examId,
    required String subjectId,
    required String topicId,
    required int pct,
    required TopicProgress? previous,
    required UserProfile profile,
    required String today,
  }) async {
    final best = previous?.bestPct;
    final b = _db.batch()
      ..set(_progress(uid, topicKey(examId, subjectId, topicId)), {
        'examId': examId,
        'subjectId': subjectId,
        'topicId': topicId,
        'bestPct': best == null || pct > best ? pct : best,
        if (previous?.completedOn == null) 'completedOn': today,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    _streak(b, uid, profile, today);
    await b.commit();
  }

  @override
  Future<void> setWeak(
    String uid, {
    required String examId,
    required String subjectId,
    required String topicId,
    required bool weak,
  }) => _progress(uid, topicKey(examId, subjectId, topicId)).set({
    'examId': examId,
    'subjectId': subjectId,
    'topicId': topicId,
    'markedWeak': weak,
    'updatedAt': FieldValue.serverTimestamp(),
  }, SetOptions(merge: true));
}

class UnavailableStudyRepository implements StudyRepository {
  const UnavailableStudyRepository();

  @override
  Future<StudyNote?> getNote(
    String examId,
    String subjectId,
    String topicId,
  ) async => null;

  @override
  Stream<Map<String, TopicProgress>> watchProgress(String uid) =>
      Stream.value(const {});

  @override
  Future<void> markNotesRead(
    String uid,
    PlanTopic topic, {
    required UserProfile profile,
    required String today,
  }) async => throw StateError('Server not configured');

  @override
  Future<void> recordTest(
    String uid, {
    required String examId,
    required String subjectId,
    required String topicId,
    required int pct,
    required TopicProgress? previous,
    required UserProfile profile,
    required String today,
  }) async => throw StateError('Server not configured');

  @override
  Future<void> setWeak(
    String uid, {
    required String examId,
    required String subjectId,
    required String topicId,
    required bool weak,
  }) async => throw StateError('Server not configured');
}
