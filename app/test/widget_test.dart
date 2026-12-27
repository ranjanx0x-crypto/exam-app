import 'package:exam_app/src/features/updates/push_service.dart';
import 'package:exam_app/src/features/doubts/doubt_repository.dart';
import 'package:exam_app/src/features/premium/billing.dart';
import 'package:exam_app/src/app.dart';
import 'package:exam_app/src/bootstrap/backend_status.dart';
import 'package:exam_app/src/core/settings/settings_repository.dart';
import 'package:exam_app/src/features/auth/auth_providers.dart';
import 'package:exam_app/src/features/auth/data/auth_repository.dart';
import 'package:exam_app/src/features/content/content_providers.dart';
import 'package:exam_app/src/features/listen/speaker.dart';
import 'package:exam_app/src/features/mock/mock_providers.dart';
import 'package:exam_app/src/features/pdf/pdf_files.dart';
import 'package:exam_app/src/features/study/study_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/fakes.dart';

Future<(FakeAuthRepository, FakeUserProfileRepository)> pumpApp(
  WidgetTester tester, {
  BackendStatus status = const BackendReady('p'),
  AuthUser? signedIn,
  FakeContentRepository? content,
  FakeAttemptRepository? attempts,
  FakeUserProfileRepository? profileRepo,
  Map<String, Object> prefsValues = const {},
  bool languageChosen = true,
  FakeStudyRepository? study,
  FakeMockRepository? mocks,
  FakeDoubtRepository? doubts,
  PremiumState premium = const PremiumState(),
  DateTime? now,
  Speaker? speaker,
  PdfFiles? pdfFiles,
}) async {
  SharedPreferences.setMockInitialValues({
    if (languageChosen) 'settings.languageChosen': true,
    ...prefsValues,
  });
  final prefs = await SharedPreferences.getInstance();
  final auth = FakeAuthRepository(initial: signedIn);
  final profiles = profileRepo ?? FakeUserProfileRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        contentRepositoryProvider.overrideWithValue(
          content ?? FakeContentRepository(),
        ),
        attemptRepositoryProvider.overrideWithValue(
          attempts ?? FakeAttemptRepository(),
        ),
        sharedPreferencesProvider.overrideWithValue(prefs),
        backendStatusProvider.overrideWithValue(status),
        authRepositoryProvider.overrideWithValue(
          status is BackendReady ? auth : const UnavailableAuthRepository(),
        ),
        userProfileRepositoryProvider.overrideWithValue(profiles),
        studyRepositoryProvider.overrideWithValue(
          study ?? FakeStudyRepository(profiles: profiles),
        ),
        pushServiceProvider.overrideWithValue(const NoopPushService()),
        billingServiceProvider.overrideWithValue(NoBillingService(premium)),
        doubtRepositoryProvider.overrideWithValue(
          doubts ?? FakeDoubtRepository(),
        ),
        mockRepositoryProvider.overrideWithValue(mocks ?? FakeMockRepository()),
        if (speaker != null) speakerProvider.overrideWithValue(speaker),
        if (pdfFiles != null) pdfFilesProvider.overrideWithValue(pdfFiles),
        clockProvider.overrideWithValue(() => now ?? DateTime(2026, 12, 14)),
      ],
      child: const ExamApp(),
    ),
  );
  await tester.pumpAndSettle();
  return (auth, profiles);
}

const asha = AuthUser(
  uid: 'u1',
  displayName: 'Asha',
  email: 'asha@example.com',
);

void main() {
  testWidgets('signed out: lands on sign-in screen', (tester) async {
    await pumpApp(tester);
    expect(find.byKey(const Key('signIn.google')), findsOneWidget);
    expect(find.byKey(const Key('signIn.offlineBanner')), findsNothing);
  });

  testWidgets('not configured: banner, sign-in explains, status lists keys', (
    tester,
  ) async {
    await pumpApp(
      tester,
      status: const BackendNotConfigured(['FIREBASE_API_KEY']),
    );
    expect(find.byKey(const Key('signIn.offlineBanner')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('signIn.google')));
    await tester.tap(find.byKey(const Key('signIn.google')));
    await tester.pumpAndSettle();
    expect(find.textContaining('no server configuration'), findsWidgets);

    await tester.tap(find.text('Server connection'));
    await tester.pumpAndSettle();
    expect(find.text('- FIREBASE_API_KEY'), findsOneWidget);
  });

  testWidgets('sign-in success: profile saved, home greets user', (
    tester,
  ) async {
    final (_, profiles) = await pumpApp(tester);
    await tester.tap(find.byKey(const Key('signIn.google')));
    await tester.pumpAndSettle();

    expect(profiles.saved, {'u1': 'en'});
    expect(find.text('Namaskar, Asha'), findsOneWidget);
  });

  testWidgets('cancelled sign-in shows no error', (tester) async {
    final (auth, _) = await pumpApp(tester);
    auth.onSignIn = () => throw const AuthFailure(AuthFailureReason.cancelled);
    await tester.tap(find.byKey(const Key('signIn.google')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('signIn.error')), findsNothing);
    expect(find.byKey(const Key('signIn.google')), findsOneWidget);
  });

  testWidgets('network failure shows message', (tester) async {
    final (auth, _) = await pumpApp(tester);
    auth.onSignIn = () => throw const AuthFailure(AuthFailureReason.network);
    await tester.tap(find.byKey(const Key('signIn.google')));
    await tester.pumpAndSettle();
    expect(find.textContaining('No internet'), findsOneWidget);
  });

  testWidgets('profile write failure signs the user back out', (tester) async {
    final (auth, profiles) = await pumpApp(tester);
    profiles.failWith = Exception('permission-denied');
    await tester.tap(find.byKey(const Key('signIn.google')));
    await tester.pumpAndSettle();
    expect(auth.signOutCalls, 1);
    expect(find.byKey(const Key('signIn.error')), findsOneWidget);
  });

  testWidgets('sign out from settings returns to sign-in', (tester) async {
    await pumpApp(tester, signedIn: asha);
    expect(find.text('Namaskar, Asha'), findsOneWidget);

    await tester.tap(find.byKey(const Key('home.settings')));
    await tester.pumpAndSettle();
    expect(find.text('asha@example.com'), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings.signOut')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings.signOutConfirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('signIn.google')), findsOneWidget);
  });

  testWidgets('delete account: confirm → request recorded → signed out', (
    tester,
  ) async {
    final (_, profiles) = await pumpApp(tester, signedIn: asha);
    await tester.tap(find.byKey(const Key('home.settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings.delete')));
    await tester.pumpAndSettle();
    expect(find.textContaining('within 7 days'), findsOneWidget);
    await tester.tap(find.byKey(const Key('settings.deleteConfirm')));
    await tester.pumpAndSettle();
    expect(profiles.deletionRequests, ['u1']);
    expect(find.byKey(const Key('signIn.google')), findsOneWidget);
    expect(find.byKey(const Key('settings.privacy')), findsNothing);
  });

  testWidgets('theme choice in settings changes the app theme', (tester) async {
    await pumpApp(tester, signedIn: asha);

    await tester.tap(find.byKey(const Key('home.settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('settings.themeMode'), 'dark');
  });
}
