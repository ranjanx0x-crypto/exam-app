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

  @override
  Stream<AdminSession?> sessions() =>
      _auth.idTokenChanges().asyncMap((u) async {
        if (u == null) return null;
        final token = await u.getIdTokenResult();
        return AdminSession(
          uid: u.uid,
          email: u.email ?? '',
          isAdmin: token.claims?['admin'] == true,
        );
      });

  @override
  Future<void> signIn() async {
    await _auth.signInWithPopup(GoogleAuthProvider());
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> refresh() async {
    await _auth.currentUser?.getIdToken(true);
  }
}
