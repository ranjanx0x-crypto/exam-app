import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bootstrap/backend_status.dart';
import '../auth/auth_providers.dart';

/// users/{uid}/doubts: the student's questions and AI answers.
abstract interface class DoubtRepository {
  Stream<List<Doubt>> watch(String uid);
  Future<void> ask(
    String uid, {
    required String text,
    String? examId,
    String? topic,
  });
  Future<void> delete(String uid, String id);
}

class FirestoreDoubtRepository implements DoubtRepository {
  FirestoreDoubtRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, Object?>> _col(String uid) =>
      _db.collection('users').doc(uid).collection('doubts');

  @override
  Stream<List<Doubt>> watch(String uid) =>
      _col(uid)
          .orderBy('createdAt', descending: true)
          .limit(50)
          .snapshots()
          .map(
            (s) => [
              for (final d in s.docs)
                Doubt.fromMap(d.id, {
                  ...d.data(),
                  'createdAt': (d.data()['createdAt'] as Timestamp?)?.toDate(),
                }),
            ],
          );

  @override
  Future<void> ask(
    String uid, {
    required String text,
    String? examId,
    String? topic,
  }) {
    // Same batch as users/{uid}.lastDoubtAt: rules allow one doubt a minute.
    final b = _db.batch()
      ..set(_col(uid).doc(), {
        'text': text,
        'examId': ?examId,
        if (topic != null && topic.isNotEmpty) 'topic': topic,
        'status': 'open',
        'createdAt': FieldValue.serverTimestamp(),
      })
      ..update(_db.collection('users').doc(uid), {
        'lastDoubtAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    return b.commit();
  }

  @override
  Future<void> delete(String uid, String id) => _col(uid).doc(id).delete();
}

class UnavailableDoubtRepository implements DoubtRepository {
  const UnavailableDoubtRepository();
  @override
  Stream<List<Doubt>> watch(String uid) => Stream.value(const []);
  @override
  Future<void> ask(
    String uid, {
    required String text,
    String? examId,
    String? topic,
  }) async => throw StateError('Server not configured');
  @override
  Future<void> delete(String uid, String id) async =>
      throw StateError('Server not configured');
}

final doubtRepositoryProvider = Provider<DoubtRepository>((ref) {
  if (ref.watch(backendStatusProvider) is! BackendReady) {
    return const UnavailableDoubtRepository();
  }
  return FirestoreDoubtRepository(FirebaseFirestore.instance);
});

final doubtsProvider = StreamProvider<List<Doubt>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(doubtRepositoryProvider).watch(uid);
});
