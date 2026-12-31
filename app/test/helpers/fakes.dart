import 'dart:async';

import 'package:exam_app/src/features/auth/data/auth_repository.dart';
import 'package:exam_app/src/features/auth/data/user_profile_repository.dart';
import 'package:exam_app/src/features/content/data/attempt_repository.dart';
import 'package:exam_app/src/features/content/data/content_repository.dart';
import 'package:exam_app/src/features/mock/data/mock_repository.dart';
import 'package:exam_app/src/features/study/data/study_repository.dart';
import 'package:exam_app/src/features/doubts/doubt_repository.dart';
import 'package:exam_core/exam_core.dart';

/// In-memory published content.
class FakeContentRepository implements ContentRepository {
  FakeContentRepository({
    this.exams = const [],
    this.subjects = const {},
    this.sets = const {},
    this.denied = const {},
    this.guides = const {},
    this.pyq = const {},
    this.calendar = const {},
    this.gkDays = const [],
    this.odishaGk = const [],
  });

  final List<GkDay> gkDays;
  final List<GkChapter> odishaGk;

  @override
  Future<List<GkDay>> getGkDays({int limit = 60}) async => gkDays;

  @override
  Future<List<GkChapter>> getOdishaGk() async => odishaGk;

  final Map<String, List<ExamEvent>> calendar;

  @override
  Future<List<ExamEvent>> getCalendar(String examId) async =>
      calendar[examId] ?? const [];

  final Map<String, PyqIndex> pyq;

  @override
  Future<PyqIndex?> getPyq(String examId) async => pyq[examId];

  final Map<String, ExamGuide> guides;

  final List<Exam> exams;
  final Map<String, List<Subject>> subjects;

  /// Raw maps, parsed like Firestore data so validation runs.
  final Map<String, Map<String, Object?>> sets;
  final Set<String> denied;

  @override
  Stream<List<Exam>> watchExams() => Stream.value(exams);

  @override
  Future<Exam?> getExam(String examId) async =>
      exams.where((e) => e.id == examId).firstOrNull;

  @override
  Future<List<Subject>> getSubjects(String examId) async =>
      subjects[examId] ?? const [];

  @override
  Future<QuestionSet> getQuestionSet(String setId) async {
    if (denied.contains(setId)) {
      throw ContentAccessDenied('questionSets/$setId');
    }
    final m = sets[setId];
    if (m == null) throw ContentNotFound('questionSets/$setId');
    return QuestionSet.fromMap(setId, m);
  }

  @override
  Future<ExamGuide?> getGuide(String examId) async => guides[examId];

  int bankReads = 0;

  @override
  Future<List<QuestionSet>> getBank(String examId) async {
    bankReads++;
    return [
      for (final e in sets.entries)
        if (e.value['examId'] == examId && !denied.contains(e.key))
          QuestionSet.fromMap(e.key, e.value),
    ];
  }
}

class FakeAttemptRepository implements AttemptRepository {
  final saved = <(String, Attempt)>[];
  final _ctrl = StreamController<List<Attempt>>.broadcast();
  Object? failWith;

  @override
  Future<void> save(String uid, Attempt attempt) async {
    if (failWith != null) throw failWith!;
    saved.add((uid, attempt));
    _ctrl.add([for (final s in saved.reversed) s.$2]);
  }

  @override
  Stream<List<Attempt>> watchRecent(String uid, {int limit = 20}) async* {
    yield [for (final s in saved.reversed) s.$2];
    yield* _ctrl.stream;
  }
}

/// In-memory auth for tests. Behaviour is scripted per test.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthUser? initial}) : _user = initial;

  AuthUser? _user;
  final _ctrl = StreamController<AuthUser?>.broadcast();

  /// What the next sign-in does: return a user or throw.
  FutureOr<AuthUser> Function() onSignIn = () =>
      const AuthUser(uid: 'u1', displayName: 'Asha', email: 'asha@example.com');
  int signOutCalls = 0;

  @override
  Stream<AuthUser?> authStateChanges() async* {
    yield _user;
    yield* _ctrl.stream;
  }

  @override
  AuthUser? get currentUser => _user;

  @override
  Future<AuthUser> signInWithGoogle() async {
    final u = await onSignIn();
    _user = u;
    _ctrl.add(u);
    return u;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    _user = null;
    _ctrl.add(null);
  }
}

class FakeUserProfileRepository implements UserProfileRepository {
  /// Default: an adult who already finished onboarding.
  FakeUserProfileRepository({
    this.profile = const UserProfile(
      birthDate: '2000-01-01',
      ageGroup: 'adult',
      goalExams: ['e1'],
      dailyMinutes: 30,
    ),
  });

  UserProfile? profile;
  final saved = <String, String>{};
  final deletionRequests = <String>[];

  @override
  Future<void> requestDeletion(String uid) async => deletionRequests.add(uid);
  final consents = <String, ParentConsent>{};
  Object? failWith;
  final _ctrl = StreamController<UserProfile?>.broadcast();

  void _emit() => _ctrl.add(profile);

  @override
  Future<void> ensureProfile(
    AuthUser user, {
    required String languageCode,
  }) async {
    if (failWith != null) throw failWith!;
    saved[user.uid] = languageCode;
  }

  @override
  Stream<UserProfile?> watchProfile(String uid) async* {
    yield profile;
    yield* _ctrl.stream;
  }

  @override
  Future<String> saveBirthDate(
    String uid,
    DateTime birthDate, {
    DateTime? today,
  }) async {
    if (failWith != null) throw failWith!;
    final group = ageOn(birthDate, today ?? DateTime.now()) >= 18
        ? 'adult'
        : 'minor';
    profile = UserProfile(
      birthDate: isoDate(birthDate),
      ageGroup: group,
      goalExams: profile?.goalExams ?? const [],
      dailyMinutes: profile?.dailyMinutes,
    );
    _emit();
    return group;
  }

  @override
  Future<void> saveParentConsent(String uid, ParentConsent consent) async {
    if (failWith != null) throw failWith!;
    consents[uid] = consent;
    profile = (profile ?? const UserProfile()).copyWith(
      parentConsent: 'pending_verification',
    );
    _emit();
  }

  final goalsSaved = <String, (List<String>, int)>{};

  @override
  Future<void> saveGoals(
    String uid, {
    required List<String> examIds,
    required int dailyMinutes,
  }) async {
    if (failWith != null) throw failWith!;
    goalsSaved[uid] = (examIds, dailyMinutes);
    profile = (profile ?? const UserProfile()).copyWith(
      goalExams: examIds,
      dailyMinutes: dailyMinutes,
    );
    _emit();
  }

  /// Used by FakeStudyRepository to mirror streak writes.
  void setStreak(int days, String last) {
    profile = profile?.copyWith(streakDays: days, lastStudyDate: last);
    _emit();
  }
}

/// In-memory notes + progress, mirroring FirestoreStudyRepository.
class FakeStudyRepository implements StudyRepository {
  FakeStudyRepository({this.notes = const {}, this.profiles});

  final Map<String, StudyNote> notes;
  final FakeUserProfileRepository? profiles;
  final progress = <String, TopicProgress>{};
  final _ctrl = StreamController<Map<String, TopicProgress>>.broadcast();

  void _emit() => _ctrl.add({...progress});

  void _streak(UserProfile p, String today) {
    final (days, last) = bumpStreak(p.streakDays, p.lastStudyDate, today);
    profiles?.setStreak(days, last);
  }

  @override
  Future<StudyNote?> getNote(
    String examId,
    String subjectId,
    String topicId,
  ) async => notes[topicKey(examId, subjectId, topicId)];

  @override
  Stream<Map<String, TopicProgress>> watchProgress(String uid) async* {
    yield {...progress};
    yield* _ctrl.stream;
  }

  @override
  Future<void> markNotesRead(
    String uid,
    PlanTopic topic, {
    required UserProfile profile,
    required String today,
  }) async {
    final old = progress[topic.key];
    progress[topic.key] = TopicProgress(
      examId: topic.examId,
      subjectId: topic.subject.id,
      topicId: topic.topic.id,
      notesRead: true,
      bestPct: old?.bestPct,
      completedOn: old?.completedOn ?? (topic.hasTest ? null : today),
      markedWeak: old?.markedWeak ?? false,
    );
    _streak(profile, today);
    _emit();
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
    final key = topicKey(examId, subjectId, topicId);
    final old = progress[key];
    progress[key] = TopicProgress(
      examId: examId,
      subjectId: subjectId,
      topicId: topicId,
      notesRead: old?.notesRead ?? false,
      bestPct: old?.bestPct == null || pct > old!.bestPct! ? pct : old.bestPct,
      completedOn: old?.completedOn ?? today,
      markedWeak: old?.markedWeak ?? false,
    );
    _streak(profile, today);
    _emit();
  }

  @override
  Future<void> setWeak(
    String uid, {
    required String examId,
    required String subjectId,
    required String topicId,
    required bool weak,
  }) async {
    final key = topicKey(examId, subjectId, topicId);
    final old = progress[key];
    progress[key] = TopicProgress(
      examId: examId,
      subjectId: subjectId,
      topicId: topicId,
      notesRead: old?.notesRead ?? false,
      bestPct: old?.bestPct,
      completedOn: old?.completedOn,
      markedWeak: weak,
    );
    _emit();
  }
}

class FakeMockRepository implements MockRepository {
  FakeMockRepository({Set<String>? seen, this.history = const []})
    : seen = seen ?? {};

  /// Newest first.
  List<MockHistoryEntry> history;
  final _ctrl = StreamController<List<MockHistoryEntry>>.broadcast();
  final Set<String> seen;
  final saved = <MockSession>[];

  @override
  Future<Set<String>> getSeen(String uid, String examId) async => {...seen};

  @override
  Future<void> save(
    String uid, {
    required String examId,
    required String title,
    required String language,
    required MockSession session,
  }) async {
    saved.add(session);
    // Through the real document shape, as Firestore would return it.
    history = [
      MockHistoryEntry.fromMap(
        'm${saved.length}',
        mockAttemptMap(
          examId: examId,
          title: title,
          language: language,
          session: session,
        ),
      ),
      ...history,
    ];
    _ctrl.add([...history]);
    seen.addAll([for (final i in session.paper.items) i.source.key]);
  }

  @override
  Stream<List<MockHistoryEntry>> watchRecent(String uid) async* {
    yield [...history];
    yield* _ctrl.stream;
  }
}

class FakeDoubtRepository implements DoubtRepository {
  final doubts = <Doubt>[];
  final _ctrl = StreamController<List<Doubt>>.broadcast();
  void _emit() => _ctrl.add([...doubts]);

  @override
  Stream<List<Doubt>> watch(String uid) async* {
    yield [...doubts];
    yield* _ctrl.stream;
  }

  @override
  Future<void> ask(
    String uid, {
    required String text,
    String? examId,
    String? topic,
  }) async {
    doubts.insert(
      0,
      Doubt(
        id: 'd${doubts.length}',
        text: text,
        status: DoubtStatus.open,
        examId: examId,
        topic: topic,
      ),
    );
    _emit();
  }

  @override
  Future<void> delete(String uid, String id) async {
    doubts.removeWhere((d) => d.id == id);
    _emit();
  }

  void answer(String id, String text) {
    final i = doubts.indexWhere((d) => d.id == id);
    final d = doubts[i];
    doubts[i] = Doubt(
      id: d.id,
      text: d.text,
      status: DoubtStatus.answered,
      answer: text,
    );
    _emit();
  }
}
