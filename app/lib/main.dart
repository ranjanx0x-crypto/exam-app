import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/app.dart';
import 'src/bootstrap/backend_status.dart';
import 'src/bootstrap/firebase_env.dart';
import 'src/core/errors/error_reporter.dart';
import 'src/core/settings/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorReporter.install();

  final results = await Future.wait([
    SharedPreferences.getInstance(),
    initBackend(FirebaseEnv.fromEnvironment()),
  ]);

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          results[0] as SharedPreferences,
        ),
        backendStatusProvider.overrideWithValue(results[1] as BackendStatus),
      ],
      child: const ExamApp(),
    ),
  );
}
