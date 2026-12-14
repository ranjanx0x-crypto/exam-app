import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

/// Signed-in admin candidate. [isAdmin] comes from the ID token's custom claim.
class AdminSession {
  const AdminSession({
    required this.uid,
    required this.email,
    required this.isAdmin,
  });
  final String uid;
  final String email;
  final bool isAdmin;
}

abstract interface class AdminAuth {
  /// null = signed out.
  Stream<AdminSession?> sessions();
  Future<void> signIn();
  Future<void> signOut();

  /// Re-reads claims (after an admin grant) without signing out.
  Future<void> refresh();
}

class FirebaseAdminAuth implements AdminAuth {
  FirebaseAdminAuth(this._auth);
  final FirebaseAuth _auth;
  final _manualRefresh = StreamController<void>.broadcast();

  /// Emits on sign-in/out and on [refresh]. Always fetches a fresh ID token
  /// so a newly granted (or removed) admin claim applies immediately instead
  /// of after the cached token expires (up to 1 hour).
  @override
  Stream<AdminSession?> sessions() {
    late final StreamController<AdminSession?> out;
    final subs = <StreamSubscription<void>>[];
    Future<void> emit() async {
      final u = _auth.currentUser;
      if (u == null) {
        out.add(null);
        return;
      }
      try {
        final token = await u.getIdTokenResult(true);
        out.add(
          AdminSession(
            uid: u.uid,
            email: u.email ?? '',
            isAdmin: token.claims?['admin'] == true,
          ),
        );
      } catch (e, s) {
        out.addError(e, s);
      }
    }

    out = StreamController<AdminSession?>(
      onListen: () {
        subs
          ..add(_auth.authStateChanges().listen((_) => emit()))
          ..add(_manualRefresh.stream.listen((_) => emit()));
      },
      onCancel: () async {
        for (final s in subs) {
          await s.cancel();
        }
      },
    );
    return out.stream;
  }

  @override
  Future<void> signIn() async {
    await _auth.signInWithPopup(GoogleAuthProvider());
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> refresh() async => _manualRefresh.add(null);
}
