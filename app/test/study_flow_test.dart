import 'package:exam_app/src/features/auth/data/auth_repository.dart';
import 'package:exam_core/exam_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'content_flow_test.dart' show content;
import 'helpers/fakes.dart';
import 'widget_test.dart' show pumpApp;

const user = AuthUser(uid: 'u1', displayName: 'Asha Das');

final note = StudyNote(
  id: 'e1--s1--t1',
  examId: 'e1',
  subjectId: 's1',
  topicId: 't1',
  title: const LocalizedText({'en': 'Topic One'}),
  body: const LocalizedText({
    'en':
        '## Key ideas\n\n- **Per cent** means out of 100.\n\n'
        '## Worked examples\n\n1. Ten per cent of 50 is 5.',
    'or': '## ମୁଖ୍ୟ କଥା\n\n- ଶତକଡ଼ା ଅର୍ଥ ପ୍ରତି 100ରେ।',
  }),
  readMinutes: 7,
  aiGenerated: true,
);

void main() {
  testWidgets('home: greeting, plan, mock action', (tester) async {
    await pumpApp(tester, signedIn: user, content: content());
    expect(find.text('Namaskar, Asha'), findsOneWidget);
    expect(find.byKey(const Key('home.todayPlan')), findsOneWidget);
    expect(find.text('0 of 1 topics'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('home.action.mock')));
    await tester.tap(find.byKey(const Key('home.action.mock')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mock.unavailable')), findsOneWidget);
  });

  testWidgets('plan topic: notes render, mark read keeps topic open, streak', (
    tester,
  ) async {
    final profiles = FakeUserProfileRepository();
    final study = FakeStudyRepository(
      notes: {note.id: note},
      profiles: profiles,
    );
    await pumpApp(
      tester,
      signedIn: user,
      content: content(),
      profileRepo: profiles,
      study: study,
    );
    await tester.ensureVisible(find.byKey(const Key('plan.topic.t1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('plan.topic.t1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('topic.notes')), findsOneWidget);
    expect(find.text('Key ideas'), findsOneWidget);
    expect(find.text('7 min read'), findsOneWidget);

    await tester.tap(find.byKey(const Key('topic.markRead')));
    await tester.pumpAndSettle();
    final p = study.progress['e1--s1--t1']!;
    expect(p.notesRead, isTrue);
    // Topic has a test, so reading alone doesn't complete it.
    expect(p.completedOn, isNull);
    expect(profiles.profile!.streakDays, 1);
    expect(find.text('Read'), findsOneWidget);

    await tester.tap(find.byKey(const Key('topic.test')));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 2'), findsOneWidget);
  });

  testWidgets('topic without notes says so; learn tab lists topics', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: user, content: content());
    await tester.tap(find.byKey(const Key('nav.learn')));
    await tester.pumpAndSettle();
    expect(find.text('1 topics · 0% complete'), findsOneWidget);
    await tester.tap(find.byKey(const Key('learn.topic.t1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('topic.noNotes')), findsOneWidget);
  });

  testWidgets('profile: language switch to Odia', (tester) async {
    await pumpApp(tester, signedIn: user, content: content());
    await tester.tap(find.byKey(const Key('nav.me')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('me.name')), findsOneWidget);
    await tester.tap(find.text('ଓଡ଼ିଆ'));
    await tester.pumpAndSettle();
    expect(find.text('ପ୍ରୋଫାଇଲ'), findsOneWidget);
  });
}
