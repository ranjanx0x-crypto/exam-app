import 'package:exam_app/src/core/router/app_router.dart';
import 'package:exam_app/src/features/auth/data/auth_repository.dart';
import 'package:exam_app/src/features/auth/data/firebase_auth_repository.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuth extends Mock implements fb.FirebaseAuth {}

class _MockGoogle extends Mock implements GoogleSignIn {}

void main() {
  const user = AuthUser(uid: 'u1');

  group('authRedirect', () {
    test('loading: stay put', () {
      expect(authRedirect(const AsyncLoading(), '/'), isNull);
    });
    test('signed out on protected page goes to sign-in', () {
      expect(authRedirect(const AsyncData(null), '/'), AppRoutes.signIn);
    });
    test('signed out may open settings and server status', () {
      expect(authRedirect(const AsyncData(null), AppRoutes.settings), isNull);
      expect(authRedirect(const AsyncData(null), AppRoutes.backend), isNull);
    });
    test('signed in on sign-in page goes home', () {
      expect(
        authRedirect(const AsyncData(user), AppRoutes.signIn),
        AppRoutes.home,
      );
    });
    test('signed in on home: stay', () {
      expect(authRedirect(const AsyncData(user), '/'), isNull);
    });
  });

  group('FirebaseAuthRepository', () {
    test('missing server client ID fails before touching Google', () async {
      final google = _MockGoogle();
      final repo = FirebaseAuthRepository(
        auth: _MockAuth(),
        googleSignIn: google,
        serverClientId: '',
      );
      await expectLater(
        repo.signInWithGoogle(),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.reason,
            'reason',
            AuthFailureReason.googleNotConfigured,
          ),
        ),
      );
      verifyZeroInteractions(google);
    });

    test('user cancelling the picker maps to cancelled', () async {
      final google = _MockGoogle();
      when(
        () => google.initialize(serverClientId: any(named: 'serverClientId')),
      ).thenAnswer((_) async {});
      when(() => google.authenticate()).thenThrow(
        const GoogleSignInException(code: GoogleSignInExceptionCode.canceled),
      );
      final repo = FirebaseAuthRepository(
        auth: _MockAuth(),
        googleSignIn: google,
        serverClientId: 'web-client',
      );
      await expectLater(
        repo.signInWithGoogle(),
        throwsA(
          isA<AuthFailure>().having(
            (f) => f.reason,
            'reason',
            AuthFailureReason.cancelled,
          ),
        ),
      );
    });
  });
}
