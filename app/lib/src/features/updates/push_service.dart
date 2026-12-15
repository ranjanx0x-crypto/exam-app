import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../bootstrap/backend_status.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/settings/settings_repository.dart';
import '../auth/auth_providers.dart';

/// FCM topics for the student's goal exams, one per exam and app language
/// (`exam-<examId>-<lang>`). The daily content run sends to these topics.
Set<String> pushTopics(Iterable<String> goalExams, String lang) => {
  for (final e in goalExams)
    if (RegExp(r'^[a-zA-Z0-9_.~%-]{1,800}$').hasMatch(e)) 'exam-$e-$lang',
};

abstract interface class PushService {
  /// Subscribes to [topics] and unsubscribes from ones no longer wanted.
  Future<void> sync(Set<String> topics);
}

class NoopPushService implements PushService {
  const NoopPushService();
  @override
  Future<void> sync(Set<String> topics) async {}
}

class FirebasePushService implements PushService {
  FirebasePushService(this._prefs, [FirebaseMessaging? fm])
    : _fm = fm ?? FirebaseMessaging.instance;
  final SharedPreferences _prefs;
  final FirebaseMessaging _fm;
  static const _key = 'push.topics';

  @override
  Future<void> sync(Set<String> topics) async {
    final had = (_prefs.getStringList(_key) ?? const []).toSet();
    if (topics.isNotEmpty && had.isEmpty) {
      // Android 13+ asks the user once; refusal just means no banners.
      await _fm.requestPermission();
    }
    for (final t in had.difference(topics)) {
      await _fm.unsubscribeFromTopic(t);
    }
    for (final t in topics.difference(had)) {
      await _fm.subscribeToTopic(t);
    }
    await _prefs.setStringList(_key, topics.toList()..sort());
  }
}

final pushServiceProvider = Provider<PushService>((ref) {
  if (ref.watch(backendStatusProvider) is! BackendReady) {
    return const NoopPushService();
  }
  return FirebasePushService(ref.watch(sharedPreferencesProvider));
});

/// Keeps topic subscriptions in step with goals and language. Watched by
/// the app root. Failures (offline, no Play services) are ignored: the
/// calendar in the app still works.
final pushSyncProvider = Provider<void>((ref) {
  final goals = ref.watch(
    userProfileProvider.select((p) => p.value?.goalExams ?? const <String>[]),
  );
  final signedIn = ref.watch(authStateProvider.select((a) => a.value != null));
  final lang =
      ref
          .watch(settingsControllerProvider.select((s) => s.locale))
          ?.languageCode ??
      'en';
  final topics = signedIn ? pushTopics(goals, lang) : <String>{};
  ref.watch(pushServiceProvider).sync(topics).catchError((_) {});
});
