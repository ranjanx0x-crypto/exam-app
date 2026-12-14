import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../bootstrap/backend_status.dart';
import 'data/auth_repository.dart';
import 'data/firebase_auth_repository.dart';
import 'data/user_profile_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  if (ref.watch(backendStatusProvider) is! BackendReady) {
    return const UnavailableAuthRepository();
  }
  return FirebaseAuthRepository(
    auth: fb.FirebaseAuth.instance,
    googleSignIn: GoogleSignIn.instance,
    serverClientId: ref.watch(firebaseEnvProvider).googleServerClientId,
  );
});

final userProfileRepositoryProvider = Provider<UserProfileRepository>((ref) {
  if (ref.watch(backendStatusProvider) is! BackendReady) {
    return const NoopUserProfileRepository();
  }
  return FirestoreUserProfileRepository(FirebaseFirestore.instance);
});

final authStateProvider = StreamProvider<AuthUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);

/// Profile of the signed-in user (null when signed out or not created yet).
final userProfileProvider = StreamProvider<UserProfile?>((ref) {
  final uid = ref.watch(authStateProvider).value?.uid;
  if (uid == null) return Stream.value(null);
  return ref.watch(userProfileRepositoryProvider).watchProfile(uid);
});
