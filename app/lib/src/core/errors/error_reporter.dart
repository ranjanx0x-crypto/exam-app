import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

/// Central place for uncaught errors.
///
/// Logs locally for now; Firebase Crashlytics is wired in here once the
/// Firebase project exists (milestone 5), so no call sites change.
abstract final class ErrorReporter {
  static void install() {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      record(details.exception, details.stack, context: 'flutter');
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      record(error, stack, context: 'platform');
      return true;
    };
  }

  static void record(Object error, StackTrace? stack, {String context = ''}) {
    developer.log(
      'Uncaught error ($context)',
      name: 'exam_app',
      error: error,
      stackTrace: stack,
      level: 1000,
    );
  }
}
