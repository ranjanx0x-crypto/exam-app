import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:exam_app/src/features/home/home_screen.dart' show WeakTile;

import 'helpers/fakes.dart';
import 'content_flow_test.dart' show content;
import 'study_flow_test.dart' show note, user;
import 'widget_test.dart' show pumpApp;

void main() {
  testWidgets('mark topic weak → shows in weak areas; ask a doubt from topic', (
    tester,
  ) async {
    final study = FakeStudyRepository(notes: {note.id: note});
    final doubts = FakeDoubtRepository();
    await pumpApp(
      tester,
      signedIn: user,
      content: content(),
      study: study,
      doubts: doubts,
    );
    await tester.ensureVisible(find.byKey(const Key('plan.topic.t1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plan.topic.t1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('topic.weak')));
    await tester.pumpAndSettle();
    expect(study.progress.values.single.markedWeak, isTrue);
    expect(find.byIcon(Icons.flag_rounded), findsOneWidget);

    await tester.tap(find.byKey(const Key('topic.doubt')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('doubt.text')), 'hi');
    await tester.tap(find.byKey(const Key('doubt.send')));
    await tester.pump();
    expect(doubts.doubts, isEmpty);
    await tester.enterText(
      find.byKey(const Key('doubt.text')),
      '  Why is the answer 25%?  ',
    );
    await tester.tap(find.byKey(const Key('doubt.send')));
    await tester.pumpAndSettle();
    expect(doubts.doubts.single.text, 'Why is the answer 25%?');
    expect(doubts.doubts.single.topic, isNotEmpty);
    expect(find.textContaining('Waiting for answer'), findsOneWidget);
    doubts.answer(doubts.doubts.single.id, 'Because 1 of 4 is 25%.');
    await tester.pumpAndSettle();
    expect(find.text('Because 1 of 4 is 25%.'), findsOneWidget);
    expect(find.byKey(const Key('doubt.expert')), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav.practice')));
    await tester.pumpAndSettle();
    expect(find.byType(WeakTile), findsOneWidget);
  });
}
