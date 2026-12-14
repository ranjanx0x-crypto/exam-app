import 'package:cloud_firestore/cloud_firestore.dart';

import 'auth_repository.dart';

/// Keeps `users/{uid}` in step with the signed-in account.
///
/// Field set must match `firebase/firestore.rules` (match /users/{uid}).
abstract interface class UserProfileRepository {
  Future<void> ensureProfile(AuthUser user, {required String languageCode});
}

class FirestoreUserProfileRepository implements UserProfileRepository {
  FirestoreUserProfileRepository(this._db);

  final FirebaseFirestore _db;

  static const collection = 'users';

  @override
  Future<void> ensureProfile(
    AuthUser user, {
    required String languageCode,
  }) async {
    final ref = _db.collection(collection).doc(user.uid);
    final snap = await ref.get();
    final common = <String, Object?>{
      'displayName': user.displayName ?? '',
      'email': user.email ?? '',
      'photoUrl': user.photoUrl ?? '',
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (snap.exists) {
      await ref.update(common);
    } else {
      await ref.set({
        ...common,
        'language': languageCode,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
}

/// No backend: nothing to store.
class NoopUserProfileRepository implements UserProfileRepository {
  const NoopUserProfileRepository();

  @override
  Future<void> ensureProfile(
    AuthUser user, {
    required String languageCode,
  }) async {}
}
