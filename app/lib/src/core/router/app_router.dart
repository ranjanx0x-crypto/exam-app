import 'package:exam_core/exam_core.dart' show patternTestCount;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_providers.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/data/user_profile_repository.dart';
import '../../features/auth/sign_in_screen.dart';
import '../../features/content/exam_screen.dart';
import '../../features/content/quiz_screen.dart';
import '../../features/gk/gk_screen.dart';
import '../../features/guide/exam_guide_screen.dart';
import '../../features/guide/prep_path_screen.dart';
import '../../features/mock/analysis_screen.dart';
import '../../features/mock/mock_screen.dart';
import '../../features/listen/listen_screen.dart';
import '../../features/pyq/pyq_screen.dart';
import '../../features/doubts/doubts_screen.dart';
import '../../features/premium/premium_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/onboarding/age_screen.dart';
import '../../features/onboarding/consent_screen.dart';
import '../../features/onboarding/goals_screen.dart';
import '../../features/onboarding/language_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/study/topic_screen.dart';
import '../settings/settings_controller.dart';
import '../../features/system/backend_status_screen.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const signIn = '/sign-in';
  static const settings = '/settings';
  static const backend = '/settings/backend';
  static const age = '/onboarding/age';
  static const consent = '/onboarding/consent';
  static const goalsOnboarding = '/onboarding/goals';
  static const welcome = '/welcome';
  static const goals = '/goals';
  static String topic(String examId, String subjectId, String topicId) =>
      '/topic/${Uri.encodeComponent(examId)}/${Uri.encodeComponent(subjectId)}/'
      '${Uri.encodeComponent(topicId)}';
  static String exam(String id) => '/exam/${Uri.encodeComponent(id)}';
  static String quiz(String setId) => '/quiz/${Uri.encodeComponent(setId)}';
  static String guide(String examId) => '/guide/${Uri.encodeComponent(examId)}';
  static String path(String examId) => '/path/${Uri.encodeComponent(examId)}';
  static String mock(String examId, {int? pattern}) =>
      '/mock/${Uri.encodeComponent(examId)}'
      '${pattern == null ? '' : '?pattern=$pattern'}';
  static String analysis(String examId, {String? testId}) =>
      '/analysis/${Uri.encodeComponent(examId)}'
      '${testId == null ? '' : '?test=${Uri.encodeQueryComponent(testId)}'}';
  static const premium = '/premium';
  static const gk = '/gk';
  static String doubts({String? topic}) => topic == null
      ? '/doubts'
      : '/doubts?topic=${Uri.encodeQueryComponent(topic)}';
  static String listen(String examId, {String? topicId}) =>
      '/listen/${Uri.encodeComponent(examId)}'
      '${topicId == null ? '' : '?topic=${Uri.encodeQueryComponent(topicId)}'}';
  static String pyq(String examId) => '/pyq/${Uri.encodeComponent(examId)}';

  /// Reachable without signing in.
  static bool isPublic(String path) =>
      path == signIn || path == welcome || path.startsWith(settings);
}

/// Where to send the user, given auth + profile state and the requested
/// path. Returns null to stay. Pure function so it is unit-testable.
///
/// Signed-in users must give their birth date, and minors need a parent's
/// consent, before reaching any content (DPDP Act, docs/DECISIONS.md).
String? authRedirect(
  AsyncValue<AuthUser?> auth,
  String path, {
  AsyncValue<UserProfile?> profile = const AsyncData(null),
  bool languageChosen = true,
}) {
  // First launch: language before anything else (spec v2 §1).
  if (!languageChosen) {
    return path == AppRoutes.welcome || path.startsWith(AppRoutes.settings)
        ? null
        : AppRoutes.welcome;
  }
  if (auth.isLoading && !auth.hasValue) return null;
  final signedIn = auth.value != null;
  if (!signedIn) {
    if (path == AppRoutes.welcome) return AppRoutes.signIn;
    return AppRoutes.isPublic(path) ? null : AppRoutes.signIn;
  }
  if (path.startsWith(AppRoutes.settings)) return null;
  if (profile.isLoading && !profile.hasValue) return null;

  final p = profile.value;
  final String? required = p == null
      ? null
      : p.needsAge
      ? AppRoutes.age
      : p.needsParentConsent
      ? AppRoutes.consent
      : p.needsGoals
      ? AppRoutes.goalsOnboarding
      : null;
  if (required != null) return path == required ? null : required;
  if (path == AppRoutes.signIn ||
      path == AppRoutes.welcome ||
      path.startsWith('/onboarding')) {
    return AppRoutes.home;
  }
  return null;
}

typedef _GateState = (AsyncValue<AuthUser?>, AsyncValue<UserProfile?>, bool);

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<_GateState>((
    ref.read(authStateProvider),
    ref.read(userProfileProvider),
    ref.read(settingsControllerProvider).languageChosen,
  ));
  ref.listen(
    authStateProvider,
    (_, next) => refresh.value = (next, refresh.value.$2, refresh.value.$3),
  );
  ref.listen(
    userProfileProvider,
    (_, next) => refresh.value = (refresh.value.$1, next, refresh.value.$3),
  );
  ref.listen(
    settingsControllerProvider.select((s) => s.languageChosen),
    (_, next) => refresh.value = (refresh.value.$1, refresh.value.$2, next),
  );
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refresh,
    redirect: (context, state) => authRedirect(
      refresh.value.$1,
      state.uri.path,
      profile: refresh.value.$2,
      languageChosen: refresh.value.$3,
    ),
    routes: [
      GoRoute(
        path: AppRoutes.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/exam/:examId',
        builder: (context, state) =>
            ExamScreen(examId: state.pathParameters['examId']!),
      ),
      GoRoute(
        path: '/quiz/:setId',
        builder: (context, state) =>
            QuizScreen(setId: state.pathParameters['setId']!),
      ),
      GoRoute(
        path: AppRoutes.gk,
        builder: (context, state) => const GkScreen(),
      ),
      GoRoute(
        path: '/guide/:examId',
        builder: (context, state) =>
            ExamGuideScreen(examId: state.pathParameters['examId']!),
      ),
      GoRoute(
        path: '/path/:examId',
        builder: (context, state) =>
            PrepPathScreen(examId: state.pathParameters['examId']!),
      ),
      GoRoute(
        path: '/mock/:examId',
        builder: (context, state) => MockScreen(
          examId: state.pathParameters['examId']!,
          pattern: switch (int.tryParse(
            state.uri.queryParameters['pattern'] ?? '',
          )) {
            final n? when n >= 1 && n <= patternTestCount => n,
            _ => null,
          },
        ),
      ),
      GoRoute(
        path: '/analysis/:examId',
        builder: (context, state) => AnalysisScreen(
          examId: state.pathParameters['examId']!,
          testId: state.uri.queryParameters['test'],
        ),
      ),
      GoRoute(
        path: AppRoutes.premium,
        builder: (context, state) => const PremiumScreen(),
      ),
      GoRoute(
        path: '/doubts',
        builder: (context, state) =>
            DoubtsScreen(topic: state.uri.queryParameters['topic']),
      ),
      GoRoute(
        path: '/listen/:examId',
        builder: (context, state) => ListenScreen(
          examId: state.pathParameters['examId']!,
          topicId: state.uri.queryParameters['topic'],
        ),
      ),
      GoRoute(
        path: '/pyq/:examId',
        builder: (context, state) =>
            PyqScreen(examId: state.pathParameters['examId']!),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.age,
        builder: (context, state) => const AgeScreen(),
      ),
      GoRoute(
        path: AppRoutes.consent,
        builder: (context, state) => const ConsentScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const LanguageScreen(),
      ),
      GoRoute(
        path: AppRoutes.goalsOnboarding,
        builder: (context, state) => const GoalsScreen(onboarding: true),
      ),
      GoRoute(
        path: AppRoutes.goals,
        builder: (context, state) => const GoalsScreen(),
      ),
      GoRoute(
        path: '/topic/:examId/:subjectId/:topicId',
        builder: (context, state) => TopicScreen(
          examId: state.pathParameters['examId']!,
          subjectId: state.pathParameters['subjectId']!,
          topicId: state.pathParameters['topicId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.backend,
        builder: (context, state) => const BackendStatusScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
