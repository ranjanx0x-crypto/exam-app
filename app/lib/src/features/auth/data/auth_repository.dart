/// Signed-in user, independent of the Firebase SDK types.
class AuthUser {
  const AuthUser({
    required this.uid,
    this.displayName,
    this.email,
    this.photoUrl,
  });

  final String uid;
  final String? displayName;
  final String? email;
  final String? photoUrl;
}

/// Why a sign-in attempt failed, in terms the UI can show.
enum AuthFailureReason {
  /// The user closed the Google account picker. Not shown as an error.
  cancelled,

  /// This build has no server configuration.
  backendUnavailable,

  /// The build lacks the Google OAuth client ID.
  googleNotConfigured,

  /// No network connection.
  network,

  /// Anything else; [AuthFailure.detail] has the technical message.
  unknown,
}

class AuthFailure implements Exception {
  const AuthFailure(this.reason, [this.detail]);

  final AuthFailureReason reason;
  final String? detail;

  @override
  String toString() =>
      'AuthFailure($reason${detail == null ? '' : ': $detail'})';
}

abstract interface class AuthRepository {
  /// Emits the current user (or null) immediately and on every change.
  Stream<AuthUser?> authStateChanges();

  AuthUser? get currentUser;

  /// Throws [AuthFailure].
  Future<AuthUser> signInWithGoogle();

  Future<void> signOut();
}

/// Used when the build has no Firebase configuration: nobody is signed in
/// and sign-in fails with a clear reason. No fake users.
class UnavailableAuthRepository implements AuthRepository {
  const UnavailableAuthRepository();

  @override
  Stream<AuthUser?> authStateChanges() => Stream.value(null);

  @override
  AuthUser? get currentUser => null;

  @override
  Future<AuthUser> signInWithGoogle() async =>
      throw const AuthFailure(AuthFailureReason.backendUnavailable);

  @override
  Future<void> signOut() async {}
}
