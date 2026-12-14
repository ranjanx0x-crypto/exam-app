import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/admin_auth.dart';
import 'data/admin_repository.dart';

/// Overridden in main() (Firebase) and in tests (fakes).
final adminAuthProvider = Provider<AdminAuth>(
  (ref) => throw UnimplementedError('adminAuthProvider not overridden'),
);
final adminRepositoryProvider = Provider<AdminRepository>(
  (ref) => throw UnimplementedError('adminRepositoryProvider not overridden'),
);

final sessionProvider = StreamProvider<AdminSession?>(
  (ref) => ref.watch(adminAuthProvider).sessions(),
);

final examsProvider = StreamProvider<List<Exam>>(
  (ref) => ref.watch(adminRepositoryProvider).watchExams(),
);

final subjectsProvider = StreamProvider.family<List<Subject>, String>(
  (ref, examId) => ref.watch(adminRepositoryProvider).watchSubjects(examId),
);
