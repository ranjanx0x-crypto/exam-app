import 'package:exam_app/src/features/mock/data/mock_repository.dart';
import 'package:exam_core/exam_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'content_flow_test.dart' show user;
import 'helpers/fakes.dart';
import 'mock_flow_test.dart' show contentWithGuide, guide, openMock;
import 'widget_test.dart' show pumpApp;

/// As saved by app versions before 0.2.3: sections without topics.
final oldTest = MockHistoryEntry.fromMap('old1', {
  'examId': 'e1',
  'title': 'Old mock',
  'score': 0,
  'maxScore': 2,
  'correct': 0,
  'wrong': 2,
  'skipped': 0,
  'questionKeys': ['set1#q1', 'set1#q2'],
  'answers': [1, 0],
  'sections': [
    {'name': 'Subject One', 'correct': 0, 'wrong': 2, 'skipped': 0},
  ],
});

/// The same test in another exam: counts in the totals only.
final otherExam = MockHistoryEntry.fromMap('x1', {
  'examId': 'e2',
  'title': 'Other exam mock',
  'correct': 2,
  'wrong': 0,
  'skipped': 1,
});

Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('no tests: the weak areas card opens a page to take one', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: user, content: contentWithGuide());
    await tapKey(tester, 'nav.practice');
    await tapKey(tester, 'practice.weak');
    expect(find.byKey(const Key('analysis.empty')), findsOneWidget);
    await tapKey(tester, 'analysis.takeTest');
    expect(find.byKey(const Key('mock.summary')), findsOneWidget);
  });

  testWidgets('a full test counts in the stats and gives an analysis', (
    tester,
  ) async {
    final mocks = FakeMockRepository();
    await pumpApp(
      tester,
      signedIn: user,
      content: contentWithGuide(),
      mocks: mocks,
    );
    await openMock(tester);
    await tester.tap(find.byKey(const Key('mock.start')));
    await tester.pump();
    // One right, one wrong, whatever the order.
    for (final right in [true, false]) {
      final first = find.text('First?').evaluate().isNotEmpty;
      final correct = first ? 0 : 1;
      await tester.tap(
        find.byKey(Key('mock.option.${right ? correct : 1 - correct}')),
      );
      await tester.pump();
      if (right) {
        await tester.tap(find.byKey(const Key('mock.next')));
        await tester.pump();
      }
    }
    await tapKey(tester, 'mock.submit');
    await tapKey(tester, 'mock.submitConfirm');
    expect(mocks.history.single.topics, {
      (subjectId: 's1', topicId: 't1'): isA<Tally>()
          .having((t) => t.correct, 'correct', 1)
          .having((t) => t.wrong, 'wrong', 1),
    });
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapKey(tester, 'nav.me');
    expect(find.text('1'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    await tapKey(tester, 'me.analysis');
    expect(
      find.byKey(const Key('analysis.section.Subject One')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('weak.t1')), findsOneWidget);
    await tapKey(tester, 'analysis.past.m1');
    expect(find.byKey(const Key('analysis.score')), findsOneWidget);
    expect(find.byKey(const Key('weak.t1')), findsOneWidget);
  });

  testWidgets('tests saved by older versions still give weak topics', (
    tester,
  ) async {
    final content = contentWithGuide();
    await pumpApp(
      tester,
      signedIn: user,
      content: content,
      mocks: FakeMockRepository(history: [oldTest, otherExam]),
    );
    await tapKey(tester, 'nav.me');
    expect(find.text('2'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    await tapKey(tester, 'nav.practice');
    // The tab alone must not download the question bank.
    expect(find.byKey(const Key('weak.t1')), findsNothing);
    expect(content.bankReads, 0);
    await tapKey(tester, 'practice.weak');
    expect(find.byKey(const Key('analysis.past.old1')), findsOneWidget);
    expect(find.byKey(const Key('analysis.past.x1')), findsNothing);
    expect(content.bankReads, 1);
    await tapKey(tester, 'weak.t1');
    expect(find.text('Topic One'), findsWidgets);
  });

  testWidgets('a past test opens from the full test page', (tester) async {
    await pumpApp(
      tester,
      signedIn: user,
      content: contentWithGuide(),
      mocks: FakeMockRepository(history: [oldTest]),
    );
    await openMock(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('mock.past.old1')),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tapKey(tester, 'mock.past.old1');
    expect(find.byKey(const Key('analysis.test')), findsOneWidget);
    expect(find.text('Old mock'), findsOneWidget);
  });

  test('saved test keeps to the fields and sizes the rules allow', () {
    final bp = guide.mock!;
    final bank = bankFrom([
      QuestionSet.fromMap('set1', {
        'examId': 'e1',
        'subjectId': 's1',
        'topicId': 't1',
        'title': 'P',
        'language': 'en',
        'version': 1,
        'questions': [
          for (var i = 0; i < 2; i++)
            {
              'id': 'q$i',
              'text': 'Q$i?',
              'options': ['a', 'b'],
              'correctIndex': 0,
            },
        ],
      }),
    ]);
    final s = MockSession(
      assembleMock(blueprint: bp, bank: bank, seen: {}, language: 'en'),
    )..submit();
    final m = mockAttemptMap(
      examId: 'e1',
      title: 'Full mock',
      language: 'en',
      session: s,
    );
    // Same list as validMockAttempt in firebase/firestore.rules.
    expect(m.keys.toSet(), {
      ...['examId', 'title', 'language', 'questionKeys', 'answers'],
      ...['correct', 'wrong', 'skipped', 'score', 'maxScore', 'sections'],
      ...['durationSeconds', 'timeTakenSeconds', 'autoSubmitted'],
      ...['startedAt', 'finishedAt'],
    });
    expect((m['questionKeys']! as List).length, (m['answers']! as List).length);
  });
}
