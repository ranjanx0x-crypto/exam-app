import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bootstrap/backend_status.dart';
import '../auth/auth_providers.dart';
import '../content/content_providers.dart';
import 'data/study_repository.dart';

final studyRepositoryProvider = Provider<StudyRepository>((ref) {
  if (ref.watch(backendStatusProvider) is! BackendReady) {
    return const UnavailableStudyRepository();
  }
  return FirestoreStudyRepository(FirebaseFirestore.instance);
});

/// Today's date; overridden in tests.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final topicProgressProvider = StreamProvider<Map<String, TopicProgress>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(const {});
  return ref.watch(studyRepositoryProvider).watchProgress(uid);
});

typedef TopicRef = ({String examId, String subjectId, String topicId});

final noteProvider = FutureProvider.autoDispose.family<StudyNote?, TopicRef>(
  (ref, t) => ref
      .watch(studyRepositoryProvider)
      .getNote(t.examId, t.subjectId, t.topicId),
);

/// Goal exam shown on Home (the first goal unless the user switched).
class SelectedGoal extends Notifier<String?> {
  @override
  String? build() => null;
  void select(String examId) => state = examId;
}

final selectedGoalProvider = NotifierProvider<SelectedGoal, String?>(
  SelectedGoal.new,
);

/// Exam id Home is showing: the selected goal if still a goal, else the first.
final activeGoalProvider = Provider<String?>((ref) {
  final parked = ref.watch(parkedExamIdsProvider);
  final goals = [
    for (final id
        in ref.watch(userProfileProvider).value?.goalExams ?? const [])
      if (!parked.contains(id)) id,
  ];
  final picked = ref.watch(selectedGoalProvider);
  if (picked != null && goals.contains(picked)) return picked;
  return goals.firstOrNull;
});

/// Today's plan for [examId]; null while loading.
final dailyPlanProvider = Provider.family<AsyncValue<DailyPlan>, String>((
  ref,
  examId,
) {
  final subjects = ref.watch(subjectsProvider(examId));
  final progress = ref.watch(topicProgressProvider);
  final minutes = ref.watch(userProfileProvider).value?.dailyMinutes;
  final today = dayString(ref.watch(clockProvider)());
  return switch ((subjects, progress)) {
    (AsyncError(:final error, :final stackTrace), _) ||
    (
      _,
      AsyncError(:final error, :final stackTrace),
    ) => AsyncError(error, stackTrace),
    (AsyncData(value: final s), AsyncData(value: final p)) => AsyncData(
      buildDailyPlan(
        examId: examId,
        subjects: s,
        progress: p,
        perDay: topicsPerDay(minutes),
        today: today,
      ),
    ),
    _ => const AsyncLoading(),
  };
});

/// Finds a syllabus topic as a [PlanTopic] (with progress) or null.
final planTopicProvider = Provider.family<AsyncValue<PlanTopic?>, TopicRef>((
  ref,
  t,
) {
  final subjects = ref.watch(subjectsProvider(t.examId));
  final progress = ref.watch(topicProgressProvider).value ?? const {};
  return subjects.whenData((list) {
    final s = list.where((s) => s.id == t.subjectId).firstOrNull;
    final topic = s?.topics.where((x) => x.id == t.topicId).firstOrNull;
    if (s == null || topic == null) return null;
    return PlanTopic(
      examId: t.examId,
      subject: s,
      topic: topic,
      progress: progress[topicKey(t.examId, s.id, topic.id)],
    );
  });
});
