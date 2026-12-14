import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_env.dart';

/// Result of trying to connect the app to Firebase at startup.
sealed class BackendStatus {
  const BackendStatus();
}

class BackendReady extends BackendStatus {
  const BackendReady(this.projectId);
  final String projectId;
}

class BackendNotConfigured extends BackendStatus {
  const BackendNotConfigured(this.missingKeys);
  final List<String> missingKeys;
}

class BackendFailed extends BackendStatus {
  const BackendFailed(this.error);
  final String error;
}

/// Signature of `Firebase.initializeApp`, injectable for tests.
typedef FirebaseInitializer = Future<void> Function(FirebaseOptions options);

Future<void> _defaultInitializer(FirebaseOptions options) async {
  await Firebase.initializeApp(options: options);
}

/// Connects to Firebase if configuration is present.
Future<BackendStatus> initBackend(
  FirebaseEnv env, {
  FirebaseInitializer initializer = _defaultInitializer,
}) async {
  if (!env.isComplete) return BackendNotConfigured(env.missingKeys);
  try {
    await initializer(env.toOptions());
    return BackendReady(env.projectId);
  } catch (e) {
    return BackendFailed(e.toString());
  }
}

/// Build-time Firebase settings. Overridden in `main()`.
final firebaseEnvProvider = Provider<FirebaseEnv>(
  (ref) => FirebaseEnv.fromEnvironment(),
);

/// Overridden in `main()` with the real startup result.
final backendStatusProvider = Provider<BackendStatus>(
  (ref) => throw UnimplementedError('backendStatusProvider not overridden'),
);
