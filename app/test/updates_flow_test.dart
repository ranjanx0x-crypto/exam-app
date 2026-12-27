import 'package:exam_app/src/features/updates/push_service.dart';
import 'package:exam_core/exam_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'content_flow_test.dart' show exam, subject, user;
import 'helpers/fakes.dart';
import 'widget_test.dart' show pumpApp;

String day(int offset) {
  final d = DateTime(2026, 12, 14).add(Duration(days: offset));
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

void main() {
  test('push topics per goal exam and language; unsafe ids skipped', () {
    expect(pushTopics(['ossc-cgl', 'bad id!'], 'or'), {'exam-ossc-cgl-or'});
  });

  testWidgets('updates: goal exam dates, soonest first, with source', (
    tester,
  ) async {
    final events = eventsFrom('e1', {
      'examName': {'en': 'Test Exam'},
      'events': [
        {
          'type': 'exam',
          'date': day(20),
          'title': {'en': 'Prelims exam'},
          'sourceUrl': 'https://ossc.gov.in/a.pdf',
        },
        {
          'type': 'lastDate',
          'date': day(3),
          'title': {'en': 'Apply online closes'},
          'sourceUrl': 'https://ossc.gov.in/b.pdf',
        },
      ],
    });
    await pumpApp(
      tester,
      signedIn: user,
      content: FakeContentRepository(
        exams: [exam],
        subjects: {
          'e1': [subject],
        },
        calendar: {'e1': events},
      ),
    );
    await tester.tap(find.byKey(const Key('nav.updates')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('updates.soon')), findsNothing);
    final first = find.byKey(const Key('updates.event.0'));
    expect(
      find.descendant(of: first, matching: find.text('Apply online closes')),
      findsOneWidget,
    );
    expect(find.textContaining('In 3 days'), findsOneWidget);
    // The source PDF opens from the update's own page, not a redirect.
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('update.title')), findsOneWidget);
    expect(find.byKey(const Key('update.pdf')), findsOneWidget);
    expect(find.byKey(const Key('update.apply')), findsNothing);
  });

  testWidgets('updates: honest empty state', (tester) async {
    await pumpApp(tester, signedIn: user);
    await tester.tap(find.byKey(const Key('nav.updates')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('updates.soon')), findsOneWidget);
  });
}
