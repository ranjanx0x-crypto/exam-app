import 'package:exam_core/exam_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'content_flow_test.dart' show exam, subject, set1, user;
import 'helpers/fakes.dart';
import 'widget_test.dart' show pumpApp;

final guide = ExamGuide.fromMap('e1', {
  'overview': {'en': 'One paper.'},
  'eligibility': [
    {
      'label': {'en': 'Age'},
      'value': {'en': '21 to 32 years'},
    },
  ],
  'stages': [
    {
      'name': {'en': 'Written test'},
      'detail': {'en': 'Objective, OMR'},
    },
  ],
  'papers': [
    {
      'name': {'en': 'Paper I'},
      'durationMinutes': 2,
      'totalMarks': 2,
      'sections': [
        {
          'name': {'en': 'Subject One'},
          'questions': 2,
          'marks': 2,
        },
      ],
    },
  ],
  'mock': {
    'name': {'en': 'Full mock'},
    'durationMinutes': 2,
    'marksPerQuestion': 1,
    'negativeMark': 0.25,
    'sections': [
      {
        'name': {'en': 'Subject One'},
        'questions': 2,
        'subjectIds': ['s1'],
      },
    ],
  },
});

FakeContentRepository contentWithGuide() => FakeContentRepository(
  exams: [exam],
  subjects: {
    'e1': [subject],
  },
  sets: {'set1': set1},
  guides: {'e1': guide},
);

Future<void> openMock(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('home.action.mock')));
  await tester.tap(find.byKey(const Key('home.action.mock')));
  await tester.pumpAndSettle();
  await tester.pump();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('guide: eligibility, stages, start preparation', (tester) async {
    await pumpApp(tester, signedIn: user, content: contentWithGuide());
    await Scrollable.ensureVisible(
      tester.element(find.byKey(const Key('home.guide'))),
      alignment: 0.5,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home.guide')));
    await tester.pumpAndSettle();
    expect(find.text('21 to 32 years'), findsOneWidget);
    expect(find.text('Written test'), findsOneWidget);
    expect(find.byKey(const Key('guide.mock')), findsOneWidget);
    await tester.tap(find.byKey(const Key('guide.start')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('path.list')), findsOneWidget);
    expect(find.byKey(const Key('path.topic.t1')), findsOneWidget);
  });

  testWidgets('mock: answer, submit, score with negative marking', (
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
    expect(find.byKey(const Key('mock.summary')), findsOneWidget);
    await tester.tap(find.byKey(const Key('mock.start')));
    await tester.pump();
    expect(find.byKey(const Key('mock.timer')), findsOneWidget);

    // Wrong answer on whichever question comes first.
    final q = find.text('First?').evaluate().isNotEmpty ? 1 : 0;
    await tester.tap(find.byKey(Key('mock.option.$q')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('mock.mark')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('mock.submit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mock.submitConfirm')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('mock.score')), findsOneWidget);
    expect(find.byKey(const Key('mock.saved')), findsOneWidget);
    expect(mocks.saved, hasLength(1));
    final r = mocks.saved.single.result!;
    expect(r.wrong, 1);
    expect(r.skipped, 1);
    expect(r.score, -0.25);
    expect(mocks.seen, hasLength(2));
  });

  testWidgets('mock: auto-submits when time runs out', (tester) async {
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
    for (var i = 0; i < 125; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mock.score')), findsOneWidget);
    expect(mocks.saved.single.result!.autoSubmitted, isTrue);
  });
}
