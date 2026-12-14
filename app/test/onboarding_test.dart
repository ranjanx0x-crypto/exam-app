import 'package:exam_app/src/core/router/app_router.dart';
import 'package:exam_app/src/features/auth/data/auth_repository.dart';
import 'package:exam_app/src/features/auth/data/user_profile_repository.dart';
import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fakes.dart';
import 'widget_test.dart' show pumpApp;

const user = AuthUser(uid: 'u1', displayName: 'Asha');

void main() {
  group('ageOn', () {
    test('counts birthdays correctly', () {
      final b = DateTime(2008, 6, 15);
      expect(ageOn(b, DateTime(2026, 6, 14)), 17);
      expect(ageOn(b, DateTime(2026, 6, 15)), 18);
      expect(isoDate(DateTime(2008, 6, 5)), '2008-06-05');
    });
  });

  group('authRedirect with profile', () {
    const signedIn = AsyncData<AuthUser?>(user);
    test('no birth date -> age step', () {
      expect(
        authRedirect(signedIn, '/', profile: const AsyncData(UserProfile())),
        AppRoutes.age,
      );
    });
    test('minor without consent -> consent step', () {
      const p = UserProfile(birthDate: '2010-01-01', ageGroup: 'minor');
      expect(
        authRedirect(signedIn, '/', profile: const AsyncData(p)),
        AppRoutes.consent,
      );
    });
    test('minor with pending consent and adults reach content', () {
      const minor = UserProfile(
        birthDate: '2010-01-01',
        ageGroup: 'minor',
        parentConsent: 'pending_verification',
      );
      const adult = UserProfile(birthDate: '2000-01-01', ageGroup: 'adult');
      expect(
        authRedirect(signedIn, '/', profile: const AsyncData(minor)),
        isNull,
      );
      expect(
        authRedirect(signedIn, AppRoutes.age, profile: const AsyncData(adult)),
        AppRoutes.home,
      );
    });
    test('settings stay reachable during onboarding', () {
      expect(
        authRedirect(
          signedIn,
          AppRoutes.settings,
          profile: const AsyncData(UserProfile()),
        ),
        isNull,
      );
    });
  });

  testWidgets('adult: age step then dashboard', (tester) async {
    final profiles = FakeUserProfileRepository(profile: const UserProfile());
    await pumpApp(tester, signedIn: user, profileRepo: profiles);
    expect(find.byKey(const Key('age.pick')), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('age.continue')))
          .onPressed,
      isNull,
    );

    await profiles.saveBirthDate('u1', DateTime(1995, 3, 3));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home.welcome')), findsOneWidget);
  });

  testWidgets('minor: consent form validates, then dashboard', (tester) async {
    final profiles = FakeUserProfileRepository(
      profile: const UserProfile(birthDate: '2011-05-05', ageGroup: 'minor'),
    );
    await pumpApp(tester, signedIn: user, profileRepo: profiles);
    expect(find.byKey(const Key('consent.submit')), findsOneWidget);

    // Submit disabled until the declaration is ticked.
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('consent.submit')))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byKey(const Key('consent.agree')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('consent.submit')));
    await tester.pumpAndSettle();
    expect(find.text('Required'), findsOneWidget);
    expect(profiles.consents, isEmpty);

    await tester.enterText(find.byKey(const Key('consent.name')), 'Ravi');
    await tester.enterText(find.byKey(const Key('consent.email')), 'bad');
    await tester.ensureVisible(find.byKey(const Key('consent.submit')));
    await tester.tap(find.byKey(const Key('consent.submit')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('consent.email')),
      'ravi@example.com',
    );
    await tester.ensureVisible(find.byKey(const Key('consent.submit')));
    await tester.tap(find.byKey(const Key('consent.submit')));
    await tester.pumpAndSettle();

    expect(profiles.consents['u1']!.parentEmail, 'ravi@example.com');
    expect(profiles.consents['u1']!.relationship, 'parent');
    expect(find.byKey(const Key('home.welcome')), findsOneWidget);
  });

  testWidgets('Odia UI: picker shows language names and switches strings', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: user);
    await tester.tap(find.byKey(const Key('home.settings')));
    await tester.pumpAndSettle();
    expect(find.text('ଓଡ଼ିଆ'), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings.lang.or')));
    await tester.pumpAndSettle();
    expect(find.text('ସେଟିଂସ'), findsOneWidget);
  });

  testWidgets('dashboard groups exams by category', (tester) async {
    const exams = [
      Exam(
        id: 'a',
        name: LocalizedText({'en': 'SSC CGL'}),
        description: LocalizedText({'en': ''}),
        order: 1,
        category: ExamCategory.centralGovt,
      ),
      Exam(
        id: 'b',
        name: LocalizedText({'en': 'OSSC CGL'}),
        description: LocalizedText({'en': ''}),
        order: 2,
        category: ExamCategory.odishaState,
      ),
    ];
    await pumpApp(
      tester,
      signedIn: user,
      content: FakeContentRepository(exams: exams),
    );
    final odisha = tester.getTopLeft(
      find.byKey(const Key('home.category.odisha_state')),
    );
    final central = tester.getTopLeft(
      find.byKey(const Key('home.category.central_govt')),
    );
    expect(odisha.dy, lessThan(central.dy));
    expect(find.byKey(const Key('home.category.entrance')), findsNothing);
  });
}
