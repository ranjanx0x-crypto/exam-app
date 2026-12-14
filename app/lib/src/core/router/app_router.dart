import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_providers.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/data/user_profile_repository.dart';
import '../../features/auth/sign_in_screen.dart';
import '../../features/content/exam_screen.dart';
import '../../features/content/quiz_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/onboarding/age_screen.dart';
import '../../features/onboarding/consent_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/system/backend_status_screen.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const signIn = '/sign-in';
  static const settings = '/settings';
  static const backend = '/settings/backend';
  static const age = '/onboarding/age';
  static const consent = '/onboarding/consent';
  static String exam(String id) => '/exam/${Uri.encodeComponent(id)}';
  static String quiz(String setId) => '/quiz/${Uri.encodeComponent(setId)}';

  /// Reachable without signing in.
  static bool isPublic(String path) =>
      path == signIn || path.startsWith(settings);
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
}) {
  if (auth.isLoading && !auth.hasValue) return null;
  final signedIn = auth.value != null;
  if (!signedIn) {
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
      : null;
  if (required != null) return path == required ? null : required;
  if (path == AppRoutes.signIn || path.startsWith('/onboarding')) {
    return AppRoutes.home;
  }
  return null;
}

typedef _GateState = (AsyncValue<AuthUser?>, AsyncValue<UserProfile?>);

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<_GateState>((
    ref.read(authStateProvider),
    ref.read(userProfileProvider),
  ));
  ref.listen(
    authStateProvider,
    (_, next) => refresh.value = (next, refresh.value.$2),
  );
  ref.listen(
    userProfileProvider,
    (_, next) => refresh.value = (refresh.value.$1, next),
  );
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refresh,
    redirect: (context, state) => authRedirect(
      refresh.value.$1,
      state.uri.path,
      profile: refresh.value.$2,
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
