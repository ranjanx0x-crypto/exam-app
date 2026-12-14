import 'package:firebase_core/firebase_core.dart';

/// Firebase configuration supplied at build time with
/// `--dart-define-from-file=env/firebase.json`.
///
/// No values are hard-coded: when a key is missing the app reports
/// "backend not configured" instead of using placeholder credentials.
class FirebaseEnv {
  const FirebaseEnv({
    required this.apiKey,
    required this.appId,
    required this.projectId,
    required this.messagingSenderId,
    this.storageBucket = '',
    this.googleServerClientId = '',
  });

  /// Reads the compile-time defines.
  factory FirebaseEnv.fromEnvironment() => const FirebaseEnv(
    apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
    appId: String.fromEnvironment('FIREBASE_APP_ID'),
    projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
    messagingSenderId: String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
    storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
    googleServerClientId: String.fromEnvironment('GOOGLE_SERVER_CLIENT_ID'),
  );

  /// Builds from a map (same keys as `env/firebase.example.json`).
  factory FirebaseEnv.fromMap(Map<String, String?> map) => FirebaseEnv(
    apiKey: map[keyApiKey]?.trim() ?? '',
    appId: map[keyAppId]?.trim() ?? '',
    projectId: map[keyProjectId]?.trim() ?? '',
    messagingSenderId: map[keyMessagingSenderId]?.trim() ?? '',
    storageBucket: map[keyStorageBucket]?.trim() ?? '',
    googleServerClientId: map[keyGoogleServerClientId]?.trim() ?? '',
  );

  static const keyApiKey = 'FIREBASE_API_KEY';
  static const keyAppId = 'FIREBASE_APP_ID';
  static const keyProjectId = 'FIREBASE_PROJECT_ID';
  static const keyMessagingSenderId = 'FIREBASE_MESSAGING_SENDER_ID';
  static const keyStorageBucket = 'FIREBASE_STORAGE_BUCKET';

  /// OAuth "web" client ID; Android Google sign-in needs it to get an ID token.
  static const keyGoogleServerClientId = 'GOOGLE_SERVER_CLIENT_ID';

  final String googleServerClientId;
  final String apiKey;
  final String appId;
  final String projectId;
  final String messagingSenderId;
  final String storageBucket;

  /// Required keys that are empty.
  List<String> get missingKeys => [
    if (apiKey.isEmpty) keyApiKey,
    if (appId.isEmpty) keyAppId,
    if (projectId.isEmpty) keyProjectId,
    if (messagingSenderId.isEmpty) keyMessagingSenderId,
  ];

  bool get isComplete => missingKeys.isEmpty;

  FirebaseOptions toOptions() {
    if (!isComplete) {
      throw StateError('Firebase config incomplete: ${missingKeys.join(', ')}');
    }
    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      projectId: projectId,
      messagingSenderId: messagingSenderId,
      storageBucket: storageBucket.isEmpty ? null : storageBucket,
    );
  }
}
