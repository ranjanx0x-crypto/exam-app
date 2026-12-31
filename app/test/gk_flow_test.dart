import 'package:exam_core/exam_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'content_flow_test.dart' show exam, subject, user;
import 'helpers/fakes.dart';
import 'widget_test.dart' show pumpApp;

Map<String, Object?> set(String id) => {
  'examId': 'daily-gk',
  'subjectId': 'current-affairs',
  'topicId': '2026-12-31',
  'title': {'en': 'Daily quiz'},
  'language': 'en',
  'version': 1,
  'premium': false,
  'published': true,
  'questions': [
    {
      'id': 'q1',
      'text': 'Capital of Odisha?',
      'options': ['Cuttack', 'Bhubaneswar'],
      'correctIndex': 1,
    },
  ],
};

void main() {
  Future<void> open(WidgetTester tester, FakeContentRepository c) async {
    await pumpApp(tester, signedIn: user, content: c);
    final card = find.byKey(const Key('home.gk'));
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
  }

  testWidgets('GK: news with filter, daily facts, quiz and Odisha book', (
    tester,
  ) async {
    await open(
      tester,
      FakeContentRepository(
        exams: [exam],
        subjects: {
          'e1': [subject],
        },
        sets: {'q-en': set('q-en')},
        gkDays: [
          GkDay.tryParse({
            'date': '2026-12-31',
            'news': [
              for (final a in ['odisha', 'sports'])
                {
                  'area': a,
                  'title': {'en': 'News $a'},
                  'text': {'en': 'Body'},
                  'source': 'PIB',
                },
            ],
            'facts': [
              {
                'title': {'en': 'Fact one'},
                'text': {'en': 'Because'},
              },
            ],
            'quiz': {'en': 'q-en'},
          })!,
        ],
        odishaGk: const [
          GkChapter(
            id: 'a',
            order: 1,
            title: LocalizedText({'en': 'Odisha at a glance'}),
            body: LocalizedText({'en': '# One\nfirst\n# Two\nsecond'}),
          ),
        ],
      ),
    );
    expect(find.text('News odisha'), findsOneWidget);
    expect(find.text('Source: PIB'), findsNWidgets(2));
    await tester.tap(find.byKey(const Key('gk.area.sports')));
    await tester.pumpAndSettle();
    expect(find.text('News odisha'), findsNothing);
    expect(find.text('News sports'), findsOneWidget);

    await tester.tap(find.byKey(const Key('gk.tab.odisha')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('gk.chapter.0')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('gk.pageNext')));
    await tester.pumpAndSettle();
    expect(find.textContaining('second'), findsOneWidget);
    expect(find.byKey(const Key('gk.pageNext')), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('gk.tab.daily')));
    await tester.pumpAndSettle();
    expect(find.text('Fact one'), findsOneWidget);
    await tester.tap(find.byKey(const Key('gk.quiz.0')));
    await tester.pumpAndSettle();
    expect(find.text('Capital of Odisha?'), findsOneWidget);
  });

  testWidgets('GK: honest empty state', (tester) async {
    await open(
      tester,
      FakeContentRepository(
        exams: [exam],
        subjects: {
          'e1': [subject],
        },
      ),
    );
    expect(find.byKey(const Key('gk.empty')), findsOneWidget);
  });
}
