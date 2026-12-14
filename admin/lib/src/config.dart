import 'package:firebase_core/firebase_core.dart';

/// Firebase web config from `--dart-define-from-file=env/firebase.dev.json`.
/// Returns null when incomplete, so the UI can say so instead of guessing.
FirebaseOptions? firebaseOptionsFromEnvironment() {
  const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  const appId = String.fromEnvironment('FIREBASE_APP_ID');
  const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  const sender = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  const authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  const bucket = String.fromEnvironment('FIREBASE_STORAGE_BUCKET');
  if ([apiKey, appId, projectId, sender, authDomain].any((v) => v.isEmpty)) {
    return null;
  }
  return const FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    projectId: projectId,
    messagingSenderId: sender,
    authDomain: authDomain,
    storageBucket: bucket == '' ? null : bucket,
  );
}
