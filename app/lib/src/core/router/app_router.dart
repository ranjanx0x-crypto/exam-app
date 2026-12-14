import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_providers.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/sign_in_screen.dart';
import '../../features/content/exam_screen.dart';
import '../../features/content/quiz_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/settings/settings_screen.dart';
import '../../features/system/backend_status_screen.dart';

abstract final class AppRoutes {
  static const home = '/';
  static const signIn = '/sign-in';
  static const settings = '/settings';
  static const backend = '/settings/backend';
  static String exam(String id) => '/exam/${Uri.encodeComponent(id)}';
  static String quiz(String setId) => '/quiz/${Uri.encodeComponent(setId)}';

  /// Reachable without signing in.
  static bool isPublic(String path) =>
      path == signIn || path.startsWith(settings);
}

/// Where to send the user, given the auth state and the requested path.
/// Returns null to stay. Pure function so it is unit-testable.
String? authRedirect(AsyncValue<AuthUser?> auth, String path) {
  if (auth.isLoading && !auth.hasValue) return null;
  final signedIn = auth.value != null;
  if (!signedIn && !AppRoutes.isPublic(path)) return AppRoutes.signIn;
  if (signedIn && path == AppRoutes.signIn) return AppRoutes.home;
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<AsyncValue<AuthUser?>>(
    ref.read(authStateProvider),
  );
  ref.listen(authStateProvider, (_, next) => refresh.value = next);
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: refresh,
    redirect: (context, state) => authRedirect(refresh.value, state.uri.path),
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
