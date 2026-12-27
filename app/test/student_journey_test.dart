// End-to-end student journey on the real app widgets with in-memory
// backends: first launch → sign-in → age → goals → home plan → notes →
// topic test → mock test → updates/doubt. Runs in CI (`flutter test`).
import 'package:exam_app/src/features/auth/data/user_profile_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'content_flow_test.dart' show exam, set1, subject;
import 'helpers/fakes.dart';
import 'mock_flow_test.dart' show guide;
import 'study_flow_test.dart' show note;
import 'widget_test.dart' show pumpApp;

Future<void> settle(WidgetTester t) async {
  await t.pumpAndSettle();
  await t.pump();
  await t.pumpAndSettle();
}

void main() {
  testWidgets('new student: onboarding → study → practice → mock', (
    tester,
  ) async {
    final profiles = FakeUserProfileRepository(profile: const UserProfile());
    final study = FakeStudyRepository(
      notes: {note.id: note},
      profiles: profiles,
    );
    final attempts = FakeAttemptRepository();
    final mocks = FakeMockRepository();
    final doubts = FakeDoubtRepository();
    await pumpApp(
      tester,
      languageChosen: false,
      profileRepo: profiles,
      study: study,
      attempts: attempts,
      mocks: mocks,
      doubts: doubts,
      content: FakeContentRepository(
        exams: [exam],
        subjects: {
          'e1': [subject],
        },
        sets: {'set1': set1},
        guides: {'e1': guide},
      ),
    );

    // 1. Language, then Google sign-in.
    await tester.tap(find.byKey(const Key('lang.en')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('signIn.google')));
    await settle(tester);

    // 2. Age step (date picker replaced by the repository call it makes).
    expect(find.byKey(const Key('age.pick')), findsOneWidget);
    await profiles.saveBirthDate('u1', DateTime(1999, 5, 5));
    await settle(tester);

    // 3. Goal exam + daily time.
    await tester.tap(find.byKey(const Key('goals.exam.e1')));
    await tester.tap(find.byKey(const Key('goals.minutes.60')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goals.save')));
    await settle(tester);
    expect(find.byKey(const Key('home.todayPlan')), findsOneWidget);

    // 4. Today's plan: read notes, mark read.
    await tester.ensureVisible(find.byKey(const Key('plan.topic.t1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plan.topic.t1')));
    await settle(tester);
    expect(find.byKey(const Key('topic.notes')), findsOneWidget);
    await tester.tap(find.byKey(const Key('topic.markRead')));
    await settle(tester);
    expect(study.progress['e1--s1--t1']!.notesRead, isTrue);

    // 5. Topic test: one right, one wrong → saved attempt, progress 50%.
    await tester.tap(find.byKey(const Key('topic.test')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('quiz.option.0')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('quiz.next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quiz.option.2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('quiz.finish')));
    await settle(tester);
    expect(find.byKey(const Key('quiz.score')), findsOneWidget);
    expect(attempts.saved, hasLength(1));
    expect(attempts.saved.single.$2.correct, 1);
    expect(study.progress['e1--s1--t1']!.bestPct, 50);
    expect(study.progress['e1--s1--t1']!.weak, isTrue);

    // 6. Back home → full mock, submit → graded and saved.
    await tester.ensureVisible(find.byKey(const Key('quiz.done')));
    await tester.tap(find.byKey(const Key('quiz.done')));
    await settle(tester);
    while (find.byKey(const Key('home.action.mock')).evaluate().isEmpty) {
      await tester.pageBack();
      await settle(tester);
    }
    await tester.ensureVisible(find.byKey(const Key('home.action.mock')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('home.action.mock')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('mock.start')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('mock.submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mock.submitConfirm')));
    await settle(tester);
    expect(find.byKey(const Key('mock.score')), findsOneWidget);
    expect(mocks.saved, hasLength(1));

    // 7. Weak topic surfaced in Practice; ask a doubt from there.
    await tester.pageBack();
    await settle(tester);
    if (find.byKey(const Key('mock.leaveConfirm')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('mock.leaveConfirm')));
      await settle(tester);
    }
    await tester.tap(find.byKey(const Key('nav.practice')));
    await settle(tester);
    await tester.ensureVisible(find.byKey(const Key('practice.doubt')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('practice.doubt')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const Key('doubt.text')),
      'How do I solve the second question?',
    );
    await tester.tap(find.byKey(const Key('doubt.send')));
    await settle(tester);
    expect(doubts.doubts, hasLength(1));
  });
}
