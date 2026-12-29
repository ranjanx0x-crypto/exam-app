import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bootstrap/backend_status.dart';
import '../auth/auth_providers.dart';
import '../content/content_providers.dart';
import '../study/study_providers.dart';
import 'data/mock_repository.dart';

final mockRepositoryProvider = Provider<MockRepository>((ref) {
  if (ref.watch(backendStatusProvider) is! BackendReady) {
    return const UnavailableMockRepository();
  }
  return FirestoreMockRepository(FirebaseFirestore.instance);
});

/// Latest full tests of every exam, newest first.
final recentMocksProvider = StreamProvider<List<MockHistoryEntry>>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(const []);
  return ref.watch(mockRepositoryProvider).watchRecent(uid);
});

/// Latest full tests of one exam.
final mockHistoryProvider =
    Provider.family<AsyncValue<List<MockHistoryEntry>>, String>(
      (ref, examId) => ref
          .watch(recentMocksProvider)
          .whenData(
            (l) => [
              for (final e in l)
                if (e.examId == examId) e,
            ],
          ),
    );

/// Weak topics look at this many latest full tests, so old mistakes fade.
const analysedTests = 5;

/// The exam's questions by key, only for full tests saved without topics
/// (before 0.2.3). Empty, and no reads, when every test has them.
final _oldTestBankProvider =
    FutureProvider.family<Map<String, BankQuestion>, String>((
      ref,
      examId,
    ) async {
      final needed = ref.watch(
        mockHistoryProvider(examId)
            .select((h) => h.value?.any((e) => e.topics == null) ?? false),
      );
      if (!needed) return const {};
      final sets = await ref.watch(contentRepositoryProvider).getBank(examId);
      return {for (final q in bankFrom(sets)) q.key: q};
    });

/// [oldTests] also works out tests saved before 0.2.3, which downloads the
/// exam's questions. Only the analysis page asks for it: the tabs load at
/// every app start and must not spend the free daily reads.
typedef AnalysisRef = ({String examId, bool oldTests});

/// Results per topic for each full test of an exam, by test id.
final testTopicsProvider =
    Provider.family<Map<String, TopicTallies>, AnalysisRef>((ref, arg) {
      final examId = arg.examId;
      final tests = ref.watch(mockHistoryProvider(examId)).value ?? const [];
      final bank = arg.oldTests
          ? ref.watch(_oldTestBankProvider(examId)).value ?? const {}
          : const <String, BankQuestion>{};
      return {
        for (final e in tests)
          e.id:
              e.topics ??
              topicTallies([
                for (final k in e.questionKeys) bank[k],
              ], e.answers),
      };
    });

/// A topic to improve; [tally] is null when it comes from topic tests or the
/// student marked it.
typedef WeakTopic = ({PlanTopic topic, Tally? tally});

/// Weak entries of [tallies] that are still in the syllabus, weakest first.
List<WeakTopic> weakSyllabusTopics(
  String examId,
  List<Subject> subjects,
  TopicTallies tallies,
) => [
  for (final MapEntry(:key, :value) in weakest(tallies))
    for (final s in subjects)
      if (s.id == key.subjectId)
        for (final t in s.topics)
          if (t.id == key.topicId)
            (
              topic: PlanTopic(examId: examId, subject: s, topic: t),
              tally: value,
            ),
];

/// Weak topics of an exam from topic tests, the student's marks and the
/// latest full tests.
final weakTopicsProvider = Provider.family<List<WeakTopic>, AnalysisRef>((
  ref,
  arg,
) {
  final examId = arg.examId;
  final plan = ref.watch(dailyPlanProvider(examId)).value;
  final subjects = ref.watch(subjectsProvider(examId)).value ?? const [];
  final own = plan?.weak ?? const <PlanTopic>[];
  final keys = {for (final t in own) t.key};
  final tallies = sumTallies(
    ref.watch(testTopicsProvider(arg)).values.take(analysedTests),
  );
  return [
    for (final t in own) (topic: t, tally: null),
    for (final w in weakSyllabusTopics(examId, subjects, tallies))
      if (!keys.contains(w.topic.key)) w,
  ];
});
