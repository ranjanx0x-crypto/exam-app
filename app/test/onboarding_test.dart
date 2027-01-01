import 'package:exam_app/src/core/router/app_router.dart';
import 'package:exam_app/src/features/auth/data/auth_repository.dart';
import 'package:exam_app/src/features/auth/data/user_profile_repository.dart';
import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
        goalExams: ['e1'],
      );
      const adult = UserProfile(
        birthDate: '2000-01-01',
        ageGroup: 'adult',
        goalExams: ['e1'],
      );
      expect(
        authRedirect(signedIn, '/', profile: const AsyncData(minor)),
        isNull,
      );
      expect(
        authRedirect(signedIn, AppRoutes.age, profile: const AsyncData(adult)),
        AppRoutes.home,
      );
    });
    test('no goal exams -> goals step', () {
      const p = UserProfile(birthDate: '2000-01-01', ageGroup: 'adult');
      expect(
        authRedirect(signedIn, '/', profile: const AsyncData(p)),
        AppRoutes.goalsOnboarding,
      );
    });
    test('first launch: language picker before everything', () {
      expect(
        authRedirect(const AsyncData(null), '/', languageChosen: false),
        AppRoutes.welcome,
      );
      expect(
        authRedirect(signedIn, AppRoutes.signIn, languageChosen: false),
        AppRoutes.welcome,
      );
      expect(
        authRedirect(const AsyncData(null), AppRoutes.welcome),
        AppRoutes.signIn,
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
    expect(find.byKey(const Key('goals.save')), findsOneWidget);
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
    expect(find.byKey(const Key('goals.save')), findsOneWidget);
  });

  testWidgets('Odia UI: picker shows language names and switches strings', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: user);
    await tester.tap(find.byKey(const Key('home.settings')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('settings.lang.or')));
    await tester.pumpAndSettle();
    expect(find.text('ଓଡ଼ିଆ'), findsOneWidget);

    await tester.tap(find.byKey(const Key('settings.lang.or')));
    await tester.pumpAndSettle();
    expect(find.text('ସେଟିଂସ'), findsOneWidget);
  });

  testWidgets('goals: exams grouped by category, saved, then home', (
    tester,
  ) async {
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
    final profiles = FakeUserProfileRepository(
      profile: const UserProfile(birthDate: '2000-01-01', ageGroup: 'adult'),
    );
    await pumpApp(
      tester,
      signedIn: user,
      profileRepo: profiles,
      content: FakeContentRepository(exams: exams),
    );
    final odisha = tester.getTopLeft(
      find.byKey(const Key('goals.category.odisha_state')),
    );
    final central = tester.getTopLeft(
      find.byKey(const Key('goals.category.central_govt')),
    );
    expect(odisha.dy, lessThan(central.dy));
    expect(find.byKey(const Key('goals.category.entrance')), findsNothing);

    // Nothing picked: explained, not saved.
    await tester.tap(find.byKey(const Key('goals.save')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('goals.error')), findsOneWidget);
    expect(profiles.goalsSaved, isEmpty);

    await tester.tap(find.byKey(const Key('goals.exam.b')));
    await tester.tap(find.byKey(const Key('goals.minutes.60')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goals.save')));
    await tester.pumpAndSettle();
    expect(profiles.goalsSaved['u1']!.$1, ['b']);
    expect(profiles.goalsSaved['u1']!.$2, 60);
    expect(find.byKey(const Key('home.welcome')), findsOneWidget);
    expect(find.text('OSSC CGL'), findsWidgets);
  });

  testWidgets('goals: parked school exams are hidden but kept in the profile', (
    tester,
  ) async {
    const school = Exam(
      id: 'neet',
      name: LocalizedText({'en': 'NEET'}),
      description: LocalizedText({'en': 'd'}),
      order: 1,
      category: ExamCategory.entrance,
    );
    const other = Exam(
      id: 'jee',
      name: LocalizedText({'en': 'JEE'}),
      description: LocalizedText({'en': 'd'}),
      order: 2,
      category: ExamCategory.entrance,
    );
    const job = Exam(
      id: 'ssc',
      name: LocalizedText({'en': 'SSC'}),
      description: LocalizedText({'en': 'd'}),
      order: 3,
      category: ExamCategory.centralGovt,
    );
    final profiles = FakeUserProfileRepository(
      profile: UserProfile(
        birthDate: '1999-01-01',
        ageGroup: 'adult',
        goalExams: const ['neet'],
      ),
    );
    await pumpApp(
      tester,
      signedIn: const AuthUser(uid: 'u1', displayName: 'Asha'),
      profileRepo: profiles,
      content: FakeContentRepository(exams: [school, other, job]),
    );
    // Nothing chosen among job exams: pick one on the first page.
    expect(find.byKey(const Key('home.exam.neet')), findsNothing);
    expect(find.byKey(const Key('home.exam.jee')), findsNothing);
    expect(find.byKey(const Key('home.action.mock')), findsNothing);
    await tester.tap(find.byKey(const Key('home.exam.ssc')));
    await tester.pumpAndSettle();
    expect(profiles.goalsSaved['u1']!.$1, ['neet', 'ssc']);
  });

  testWidgets('home groups exams by board', (tester) async {
    Exam exam(String id, int order, ExamCategory category) => Exam(
      id: id,
      name: LocalizedText({'en': id}),
      description: const LocalizedText({'en': 'd'}),
      order: order,
      category: category,
    );
    final profiles = FakeUserProfileRepository(
      profile: UserProfile(
        birthDate: '1999-01-01',
        ageGroup: 'adult',
        goalExams: const ['ossc-x'],
      ),
    );
    await pumpApp(
      tester,
      signedIn: const AuthUser(uid: 'u1', displayName: 'Asha'),
      profileRepo: profiles,
      content: FakeContentRepository(
        exams: [
          exam('ossc-x', 1, ExamCategory.centralGovt),
          exam('osssc-y', 2, ExamCategory.centralGovt),
          exam('ssc-z', 3, ExamCategory.centralGovt),
        ],
      ),
    );
    // Opens on the board of the chosen exam.
    expect(find.byKey(const Key('home.exam.ossc-x')), findsOneWidget);
    expect(find.byKey(const Key('home.exam.osssc-y')), findsNothing);
    await tester.tap(find.byKey(const Key('home.board.osssc')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('home.exam.osssc-y')), findsOneWidget);
    expect(find.byKey(const Key('home.exam.ossc-x')), findsNothing);
  });

  testWidgets('first launch: Odia picked before sign-in', (tester) async {
    await pumpApp(tester, languageChosen: false);
    expect(find.byKey(const Key('lang.or')), findsOneWidget);
    expect(find.byKey(const Key('signIn.google')), findsNothing);
    await tester.tap(find.byKey(const Key('lang.or')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('signIn.google')), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('settings.locale'), 'or');
    expect(prefs.getBool('settings.languageChosen'), isTrue);
  });
}
