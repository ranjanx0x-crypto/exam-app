import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bootstrap/backend_status.dart';
import '../auth/auth_providers.dart';
import 'data/mock_repository.dart';

final mockRepositoryProvider = Provider<MockRepository>((ref) {
  if (ref.watch(backendStatusProvider) is! BackendReady) {
    return const UnavailableMockRepository();
  }
  return FirestoreMockRepository(FirebaseFirestore.instance);
});

final mockHistoryProvider = StreamProvider.autoDispose
    .family<List<MockHistoryEntry>, String>((ref, examId) {
      final uid = ref.watch(authStateProvider).value?.uid;
      if (uid == null) return Stream.value(const []);
      return ref.watch(mockRepositoryProvider).watchRecent(uid, examId);
    });
