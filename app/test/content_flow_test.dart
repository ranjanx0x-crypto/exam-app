import 'package:exam_app/src/features/auth/data/auth_repository.dart';
import 'package:exam_core/exam_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/fakes.dart';
import 'widget_test.dart' show pumpApp;

const user = AuthUser(uid: 'u1', displayName: 'Asha');

const exam = Exam(
  id: 'e1',
  name: LocalizedText({'en': 'Exam One'}),
  description: LocalizedText({'en': 'Desc'}),
  order: 1,
  category: ExamCategory.odishaState,
);

const subject = Subject(
  id: 's1',
  name: LocalizedText({'en': 'Subject One'}),
  order: 1,
  topics: [
    Topic(
      id: 't1',
      name: LocalizedText({'en': 'Topic One'}),
      sets: [
        SetSummary(
          id: 'set1',
          title: LocalizedText({'en': 'Practice 1'}),
          questionCount: 2,
          premium: false,
        ),
        SetSummary(
          id: 'paid',
          title: LocalizedText({'en': 'Premium 1'}),
          questionCount: 50,
          premium: true,
        ),
      ],
    ),
  ],
);

Map<String, Object?> set1 = {
  'examId': 'e1',
  'subjectId': 's1',
  'topicId': 't1',
  'title': 'Practice 1',
  'language': 'en',
  'version': 1,
  'questions': [
    {
      'id': 'q1',
      'text': 'First?',
      'options': ['Yes', 'No'],
      'correctIndex': 0,
      'explanation': 'It is first.',
    },
    {
      'id': 'q2',
      'text': 'Second?',
      'options': ['One', 'Two', 'Three'],
      'correctIndex': 1,
    },
  ],
};

FakeContentRepository content({Map<String, Map<String, Object?>>? sets}) =>
    FakeContentRepository(
      exams: [exam],
      subjects: {
        'e1': [subject],
      },
      sets: sets ?? {'set1': set1},
    );

Future<void> openSet(WidgetTester tester, String setKey) async {
  await tester.tap(find.byKey(const Key('nav.practice')));
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const Key('practice.topic')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('practice.topic')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('exam.subject.s1')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('exam.topic.t1')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(setKey)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('dashboard: empty state when nothing is published', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: user);
    expect(
      find.text('The syllabus for this exam is being prepared.'),
      findsOneWidget,
    );
  });

  testWidgets('full practice flow saves attempt and updates dashboard', (
    tester,
  ) async {
    final attempts = FakeAttemptRepository();
    final study = FakeStudyRepository();
    await pumpApp(
      tester,
      signedIn: user,
      content: content(),
      attempts: attempts,
      study: study,
    );
    expect(find.text('Exam One'), findsWidgets);
    // Today's plan offers the only topic.
    expect(find.byKey(const Key('plan.topic.t1')), findsOneWidget);

    await openSet(tester, 'exam.set.set1');
    expect(find.text('Question 1 of 2'), findsOneWidget);

    await tester.tap(find.byKey(const Key('quiz.option.0')));
    await tester.pumpAndSettle();
    expect(find.text('Correct'), findsOneWidget);
    expect(find.text('It is first.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('quiz.next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quiz.option.2')));
    await tester.pumpAndSettle();
    expect(find.text('Incorrect'), findsOneWidget);

    await tester.tap(find.byKey(const Key('quiz.finish')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quiz.score')), findsOneWidget);
    expect(find.text('1/2'), findsOneWidget);
    expect(find.byKey(const Key('quiz.saved')), findsOneWidget);

    expect(attempts.saved, hasLength(1));
    final (uid, a) = attempts.saved.single;
    expect(uid, 'u1');
    expect(a.answers, [0, 2]);
    expect((a.correct, a.wrong, a.skipped), (1, 1, 0));

    await tester.ensureVisible(find.byKey(const Key('quiz.done')));
    await tester.tap(find.byKey(const Key('quiz.done')));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav.home')));
    await tester.pumpAndSettle();
    // Topic test completes the topic and feeds the plan.
    final p = study.progress['e1--s1--t1']!;
    expect((p.bestPct, p.completedOn), (50, '2026-12-14'));
    expect(
      find.text("Today's plan is done. Great work! Come back tomorrow."),
      findsNothing,
    ); // syllabus complete message wins
    expect(find.textContaining('finished the whole syllabus'), findsOneWidget);
    // Weak topic (50% < 60%) is listed in Practice, accuracy in Profile.
    await tester.tap(find.byKey(const Key('nav.practice')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('weak.t1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('nav.me')));
    await tester.pumpAndSettle();
    expect(find.text('50%'), findsWidgets);
  });

  testWidgets('save failure is shown with retry', (tester) async {
    final attempts = FakeAttemptRepository()..failWith = Exception('offline');
    await pumpApp(
      tester,
      signedIn: user,
      content: content(),
      attempts: attempts,
    );
    await openSet(tester, 'exam.set.set1');
    await tester.tap(find.byKey(const Key('quiz.next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quiz.finish')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quiz.saveFailed')), findsOneWidget);
    expect(find.text('0/2'), findsOneWidget);

    attempts.failWith = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quiz.saved')), findsOneWidget);
  });

  testWidgets('premium set is locked and not tappable', (tester) async {
    await pumpApp(tester, signedIn: user, content: content());
    await tester.tap(find.byKey(const Key('nav.practice')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('practice.topic')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('practice.topic')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exam.subject.s1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exam.topic.t1')));
    await tester.pumpAndSettle();
    final tile = tester.widget<ListTile>(
      find.byKey(const Key('exam.set.paid')),
    );
    expect(tile.enabled, isFalse);
    expect(find.textContaining('Premium (coming soon)'), findsOneWidget);
  });

  testWidgets('broken set shows content error instead of crashing', (
    tester,
  ) async {
    final broken = {
      ...set1,
      'questions': [
        {
          'id': 'q1',
          'text': 'Bad',
          'options': ['A', 'B'],
          'correctIndex': 5,
        },
      ],
    };
    await pumpApp(
      tester,
      signedIn: user,
      content: content(sets: {'set1': broken}),
    );
    await openSet(tester, 'exam.set.set1');
    expect(find.byKey(const Key('quiz.error')), findsOneWidget);
    expect(find.textContaining('content error'), findsOneWidget);
  });

  testWidgets('leaving mid-quiz asks for confirmation', (tester) async {
    await pumpApp(tester, signedIn: user, content: content());
    await openSet(tester, 'exam.set.set1');
    await tester.tap(find.byKey(const Key('quiz.option.1')));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Leave this quiz?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('quiz.leaveConfirm')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('exam.topic.t1')), findsOneWidget);
  });

  testWidgets('practice timer counts down and auto-finishes', (tester) async {
    await pumpApp(tester, signedIn: user, content: content());
    await openSet(tester, 'exam.set.set1');
    await tester.tap(find.byKey(const Key('quiz.timerToggle')));
    await tester.pump();
    expect(find.text('02:00'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('01:59'), findsOneWidget);
    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quiz.score')), findsOneWidget);
  });
}
