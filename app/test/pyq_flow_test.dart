import 'package:exam_app/src/features/auth/data/user_profile_repository.dart';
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
    {
      'year': 2021,
      'title': 'Exam 2021',
      'status': 'copy',
      'paperUrl': 'https://drive.google.com/uc?export=download&id=1xLmQMhp51OofT_dFkM0LXEsiZhyWYOEz',
      'testSetId': 'set1',
      'testQuestions': 2,
      'answers': 'board',
    },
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
    // Each paper says where its file and its answers come from.
    final own = find.byKey(const Key('pyq.paper.2024.0'));
    expect(
      find.descendant(
        of: own,
        matching: find.textContaining('worked out by AI'),
      ),
      findsOneWidget,
    );
    final copy = find.byKey(const Key('pyq.paper.2021.1'));
    await tester.scrollUntilVisible(copy, 200);
    await tester.pumpAndSettle();
    for (final t in [
      'Copy of the real paper',
      'correct answers from the paper',
    ]) {
      expect(
        find.descendant(of: copy, matching: find.textContaining(t)),
        findsOneWidget,
      );
    }
    expect(find.text('Take test · 2 questions'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: copy,
        matching: find.byKey(const Key('pyq.test.set1')),
      ),
    );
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

  testWidgets('pyq: a Chakiri Sathi paper is not called real, both languages', (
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
        pyq: {
          'e1': PyqIndex.fromMap('e1', {
            'practice': [
              {
                'title': {'en': 'Chakiri Sathi Practice Paper 1'},
                'questions': 100,
                'sets': {'en': 'set1', 'or': 'set1-or'},
              },
            ],
          }),
        },
      ),
    );
    await openPyq(tester);
    expect(find.text('Chakiri Sathi Practice Paper 1'), findsOneWidget);
    expect(find.text('Not a real past paper · 100 questions'), findsOneWidget);
    expect(find.text('Take test · ଓଡ଼ିଆ'), findsOneWidget);
    expect(find.textContaining('Real questions'), findsNothing);
    await tester.tap(find.byKey(const Key('pyq.practice.set1')));
    await tester.pumpAndSettle();
    expect(find.byType(QuizScreen), findsOneWidget);
  });

  testWidgets('pyq: without internet it says so and Retry loads the papers', (
    tester,
  ) async {
    final content = _Offline();
    await pumpApp(tester, signedIn: user, content: content);
    await openPyq(tester);
    expect(find.byKey(const Key('pyq.failed')), findsOneWidget);
    expect(find.byKey(const Key('pyq.patternFailed')), findsOneWidget);
    expect(find.byKey(const Key('pyq.none')), findsNothing);
    content.offline = false;
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('pyq.failed')),
        matching: find.text('Retry'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pyq.failed')), findsNothing);
    expect(find.text('Exam 2024'), findsOneWidget);
  });

  // The real exam ids of the live app: Practice tab, previous papers, Take
  // test, for each one.
  for (final id in const [
    'ossc-combined-graduate-level-cgl-examination',
    'osssc-combined-recruitment-examination-cre',
    'odisha-police-sub-inspector-si-examination',
    'odisha-civil-services-examination-ocs',
    'ssc-combined-graduate-level-cgl-examination',
    'ssc-combined-higher-secondary-level-chsl-examination',
    'rrb-non-technical-popular-categories-ntpc-examination',
    'ibps-probationary-officer-po-examination',
  ]) {
    testWidgets('$id: from Practice to a paper test and a pattern test', (
      tester,
    ) async {
      final paperId = 'pyq--$id'.substring(0, 24);
      await pumpApp(
        tester,
        signedIn: user,
        profileRepo: FakeUserProfileRepository(
          profile: UserProfile(
            birthDate: '2000-01-01',
            ageGroup: 'adult',
            goalExams: [id],
            dailyMinutes: 30,
          ),
        ),
        content: FakeContentRepository(
          exams: [
            Exam(
              id: id,
              name: exam.name,
              description: exam.description,
              order: 1,
              category: ExamCategory.odishaState,
            ),
          ],
          subjects: {
            id: [subject],
          },
          sets: {
            'set1': {...set1, 'examId': id},
            paperId: {
              ...set1,
              'examId': id,
              'subjectId': 'previous-papers',
              'topicId': paperId.substring(5),
            },
          },
          guides: {id: guide},
          pyq: {
            id: PyqIndex.fromMap(id, {
              'papers': [
                {
                  'year': 2024,
                  'title': 'Paper',
                  'status': 'official',
                  'paperUrl': 'https://www.ossc.gov.in/a.pdf',
                  'testSetId': paperId,
                },
              ],
            }),
          },
        ),
      );
      await tester.tap(find.byKey(const Key('nav.practice')));
      await tester.pumpAndSettle();
      final open = find.byKey(const Key('practice.papers'));
      await tester.ensureVisible(open);
      await tester.pumpAndSettle();
      await tester.tap(open);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(Key('pyq.test.$paperId')));
      await tester.pumpAndSettle();
      expect(find.text('Question 1 of 2'), findsOneWidget);
      GoRouter.of(tester.element(find.byType(Scaffold).last)).pop();
      await tester.pumpAndSettle();
      final last = find.byKey(const Key('pyq.pattern.$patternTestCount'));
      await tester.scrollUntilVisible(last, 200);
      await tester.pumpAndSettle();
      await tester.tap(last);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('mock.patternLabel')), findsOneWidget);
    });
  }
}

class _Offline extends FakeContentRepository {
  _Offline()
    : super(
        exams: [exam],
        subjects: {
          'e1': [subject],
        },
        sets: {'set1': set1},
        guides: {'e1': guide},
        pyq: {'e1': pyq},
      );
  bool offline = true;

  @override
  Future<PyqIndex?> getPyq(String examId) =>
      offline ? Future.error('offline') : super.getPyq(examId);

  @override
  Future<ExamGuide?> getGuide(String examId) =>
      offline ? Future.error('offline') : super.getGuide(examId);
}
