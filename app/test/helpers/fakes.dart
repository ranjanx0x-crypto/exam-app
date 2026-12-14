import 'dart:async';

import 'package:exam_app/src/features/auth/data/auth_repository.dart';
import 'package:exam_app/src/features/auth/data/user_profile_repository.dart';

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
