import 'package:exam_app/src/features/auth/data/auth_repository.dart';
import 'package:exam_app/src/features/content/domain/models.dart';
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
  await tester.tap(find.byKey(const Key('home.exam.e1')));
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
    expect(find.byKey(const Key('home.noExams')), findsOneWidget);
    expect(find.byKey(const Key('home.stats')), findsNothing);
  });

  testWidgets('full practice flow saves attempt and updates dashboard', (
    tester,
  ) async {
    final attempts = FakeAttemptRepository();
    await pumpApp(
      tester,
      signedIn: user,
      content: content(),
      attempts: attempts,
    );
    expect(find.text('Exam One'), findsOneWidget);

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
    expect(find.byKey(const Key('home.stats')), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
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
    await tester.tap(find.byKey(const Key('home.exam.e1')));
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
}
