import 'dart:async';

import 'package:exam_app/src/features/auth/data/auth_repository.dart';
import 'package:exam_app/src/features/auth/data/user_profile_repository.dart';
import 'package:exam_app/src/features/content/data/attempt_repository.dart';
import 'package:exam_app/src/features/content/data/content_repository.dart';
import 'package:exam_app/src/features/content/domain/models.dart';

/// In-memory published content.
class FakeContentRepository implements ContentRepository {
  FakeContentRepository({
    this.exams = const [],
    this.subjects = const {},
    this.sets = const {},
    this.denied = const {},
  });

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
  final saved = <String, String>{};
  Object? failWith;

  @override
  Future<void> ensureProfile(
    AuthUser user, {
    required String languageCode,
  }) async {
    if (failWith != null) throw failWith!;
    saved[user.uid] = languageCode;
  }
}
