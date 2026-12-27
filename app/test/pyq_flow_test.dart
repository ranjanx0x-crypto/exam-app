import 'package:exam_app/src/features/content/quiz_screen.dart';
import 'package:exam_core/exam_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'content_flow_test.dart' show exam, subject, set1, user;
import 'helpers/fakes.dart';
import 'mock_flow_test.dart' show guide;
import 'widget_test.dart' show pumpApp;

final pyq = PyqIndex.fromMap('e1', {
  'checkedOn': '2026-12-15',
  'papers': [
    {
      'year': 2024,
      'title': 'Exam 2024',
      'status': 'official',
      'keyUrl': 'https://www.ossc.gov.in/key.pdf',
      'testSetId': 'set1',
    },
    {
      'year': 2022,
      'title': 'Exam 2022',
      'status': 'official',
      'sourceUrl': 'https://www.ossc.gov.in/page',
    },
    {'year': 2023, 'title': 'Exam 2023', 'status': 'not_published'},
  ],
});

Future<void> openPyq(WidgetTester tester) async {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/pyq/e1');
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('pyq: official links, honest status, pattern test labelled', (
    tester,
  ) async {
    await pumpApp(
      tester,
      signedIn: user,
      content: FakeContentRepository(
        exams: [exam],
        subjects: {
          'e1': [subject],
        },
        sets: {'set1': set1},
        guides: {'e1': guide},
        pyq: {'e1': pyq},
      ),
    );
    await openPyq(tester);
    expect(find.text('Exam 2024'), findsOneWidget);
    expect(find.text('Answer key'), findsOneWidget);
    // Papers that cannot be opened here are not listed: no website buttons.
    expect(find.text('Exam 2023'), findsNothing);
    expect(find.text('Exam 2022'), findsNothing);
    expect(find.text('Official page'), findsNothing);
    await tester.tap(find.byKey(const Key('pyq.test.set1')));
    await tester.pumpAndSettle();
    expect(find.byType(QuizScreen), findsOneWidget);
    GoRouter.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('pyq.pattern.1')),
      200,
    );
    await tester.tap(find.byKey(const Key('pyq.pattern.1')));
    await tester.pumpAndSettle();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mock.patternLabel')), findsOneWidget);
    expect(find.byKey(const Key('mock.summary')), findsOneWidget);
    expect(find.byKey(const Key('mock.fresh')), findsNothing);
  });

  testWidgets('pyq: empty state without data or guide', (tester) async {
    await pumpApp(
      tester,
      signedIn: user,
      content: FakeContentRepository(
        exams: [exam],
        subjects: {
          'e1': [subject],
        },
      ),
    );
    await openPyq(tester);
    expect(find.byKey(const Key('pyq.none')), findsOneWidget);
    expect(find.byKey(const Key('pyq.noPattern')), findsOneWidget);
  });
}
