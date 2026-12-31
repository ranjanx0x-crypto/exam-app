import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bootstrap/backend_status.dart';
import '../auth/auth_providers.dart';
import 'data/attempt_repository.dart';
import 'data/content_repository.dart';
import '../study/study_providers.dart' show clockProvider;

import 'package:exam_core/exam_core.dart';

final contentRepositoryProvider = Provider<ContentRepository>((ref) {
  if (ref.watch(backendStatusProvider) is! BackendReady) {
    return const UnavailableContentRepository();
  }
  return FirestoreContentRepository(FirebaseFirestore.instance);
});

final attemptRepositoryProvider = Provider<AttemptRepository>((ref) {
  if (ref.watch(backendStatusProvider) is! BackendReady) {
    return const UnavailableAttemptRepository();
  }
  return FirestoreAttemptRepository(FirebaseFirestore.instance);
});

/// Exam groups offered for now: job exams only. School, 12th and entrance
/// exams are parked (27 Dec 2026); add their categories here to bring them
/// back. Goals and progress saved for parked exams are kept.
const offeredCategories = {ExamCategory.odishaState, ExamCategory.centralGovt};

/// Goal exams that are parked now (hidden everywhere, kept in the profile).
final parkedExamIdsProvider = Provider<Set<String>>(
  (ref) => {
    for (final e in ref.watch(examsProvider).value ?? const <Exam>[])
      if (!offeredCategories.contains(e.category)) e.id,
  },
);

final examsProvider = StreamProvider<List<Exam>>(
  (ref) => ref.watch(contentRepositoryProvider).watchExams(),
);

final examProvider = FutureProvider.family<Exam?, String>(
  (ref, examId) => ref.watch(contentRepositoryProvider).getExam(examId),
);

final subjectsProvider = FutureProvider.family<List<Subject>, String>(
  (ref, examId) => ref.watch(contentRepositoryProvider).getSubjects(examId),
);

final questionSetProvider = FutureProvider.autoDispose
    .family<QuestionSet, String>(
      (ref, setId) =>
          ref.watch(contentRepositoryProvider).getQuestionSet(setId),
    );

final recentAttemptsProvider = StreamProvider<List<Attempt>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(attemptRepositoryProvider).watchRecent(uid);
});

final guideProvider = FutureProvider.family<ExamGuide?, String>(
  (ref, examId) => ref.watch(contentRepositoryProvider).getGuide(examId),
);

final pyqProvider = FutureProvider.family<PyqIndex?, String>(
  (ref, examId) => ref.watch(contentRepositoryProvider).getPyq(examId),
);

/// Calendar of the student's goal exams: upcoming first, then recent past.
final calendarProvider = FutureProvider<List<ExamEvent>>((ref) async {
  final goals = ref.watch(
    userProfileProvider.select((p) => p.value?.goalExams ?? const <String>[]),
  );
  final parked = ref.watch(parkedExamIdsProvider);
  final repo = ref.watch(contentRepositoryProvider);
  final lists = await Future.wait(
    goals.where((id) => !parked.contains(id)).map(repo.getCalendar),
  );
  return calendarView(lists.expand((l) => l), ref.read(clockProvider)());
});

final gkDaysProvider = FutureProvider<List<GkDay>>(
  (ref) => ref.watch(contentRepositoryProvider).getGkDays(),
);

final odishaGkProvider = FutureProvider<List<GkChapter>>(
  (ref) => ref.watch(contentRepositoryProvider).getOdishaGk(),
);
