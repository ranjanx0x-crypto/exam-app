import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_repository.dart';

/// Google sign-in through Firebase Authentication.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository({
    required this._auth,
    required GoogleSignIn googleSignIn,
    required this._serverClientId,
  }) : _google = googleSignIn;

  final fb.FirebaseAuth _auth;
  final GoogleSignIn _google;
  final String _serverClientId;
  Future<void>? _googleInit;

  static AuthUser? _map(fb.User? u) => u == null
      ? null
      : AuthUser(
          uid: u.uid,
          displayName: u.displayName,
          email: u.email,
          photoUrl: u.photoURL,
        );

  @override
  Stream<AuthUser?> authStateChanges() => _auth.authStateChanges().map(_map);

  @override
  AuthUser? get currentUser => _map(_auth.currentUser);

  @override
  Future<AuthUser> signInWithGoogle() async {
    if (_serverClientId.isEmpty) {
      throw const AuthFailure(AuthFailureReason.googleNotConfigured);
    }
    try {
      await (_googleInit ??= _google.initialize(
        serverClientId: _serverClientId,
      ));
      final account = await _google.authenticate();
      final idToken = account.authentication.idToken;
      if (idToken == null) {
        throw const AuthFailure(
          AuthFailureReason.unknown,
          'Google returned no ID token',
        );
      }
      final result = await _auth.signInWithCredential(
        fb.GoogleAuthProvider.credential(idToken: idToken),
      );
      return _map(result.user)!;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const AuthFailure(AuthFailureReason.cancelled);
      }
      throw AuthFailure(
        AuthFailureReason.unknown,
        '${e.code}: ${e.description}',
      );
    } on fb.FirebaseAuthException catch (e) {
      if (e.code == 'network-request-failed') {
        throw const AuthFailure(AuthFailureReason.network);
      }
      throw AuthFailure(AuthFailureReason.unknown, '${e.code}: ${e.message}');
    }
  }

  @override
  Future<void> signOut() async {
    await _auth.signOut();
    if (_googleInit != null) {
      // Also clear the Google account choice so the picker shows next time.
      await _google.signOut();
    }
  }
}
