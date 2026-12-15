// Store screenshots from the real app widgets (not part of the test suite).
// Run on the owner's Windows PC:
//   flutter test tool/store_screenshots_test.dart --update-goldens
// PNGs (1080x2340) land in tool/shots/ → copy to docs/store/screenshots/.
import 'dart:io';

import 'package:exam_app/src/features/auth/data/auth_repository.dart';
import 'package:exam_core/exam_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../test/helpers/fakes.dart';
import '../test/mock_flow_test.dart' show guide;
import '../test/widget_test.dart' show pumpApp;

const fonts = 'C:/Users/Sasmi/dev/flutter/bin/cache/artifacts/material_fonts';

Future<void> loadFonts() async {
  Future<ByteData> f(String p) async =>
      ByteData.sublistView(File(p).readAsBytesSync());
  // 'FlutterTest' is the test default for styles without a family (e.g.
  // button labels); real phones use Roboto there.
  for (final family in ['Roboto', 'FlutterTest']) {
    final roboto = FontLoader(family);
    for (final w in ['regular', 'medium', 'bold', 'black']) {
      roboto.addFont(f('$fonts/roboto-$w.ttf'));
    }
    roboto.addFont(f('C:/Windows/Fonts/Nirmala.ttc'));
    await roboto.load();
  }
  final icons = FontLoader('MaterialIcons')
    ..addFont(f('$fonts/materialicons-regular.otf'));
  await icons.load();
}

const user = AuthUser(uid: 'u1', displayName: 'Asha Das');
const exam = Exam(
  id: 'e1',
  name: LocalizedText({'en': 'OSSC CGL', 'or': 'ଓଏସଏସସି ସିଜିଏଲ'}),
  description: LocalizedText({'en': 'Combined Graduate Level'}),
  order: 1,
  category: ExamCategory.odishaState,
);
const subject = Subject(
  id: 's1',
  name: LocalizedText({
    'en': 'Quantitative Aptitude',
    'or': 'ପରିମାଣାତ୍ମକ ଦକ୍ଷତା',
  }),
  order: 1,
  topics: [
    Topic(
      id: 't1',
      name: LocalizedText({'en': 'Percentage', 'or': 'ଶତକଡ଼ା'}),
      sets: [
        SetSummary(
          id: 'set1',
          title: LocalizedText({'en': 'Percentage practice 1'}),
          questionCount: 2,
          premium: false,
        ),
      ],
    ),
  ],
);
final set1 = <String, Object?>{
  'examId': 'e1',
  'subjectId': 's1',
  'topicId': 't1',
  'title': 'Percentage practice 1',
  'language': 'en',
  'version': 1,
  'questions': [
    {
      'id': 'q1',
      'text': 'A price rises from Rs 200 to Rs 250. What is the percentage increase?',
      'options': ['20%', '25%', '30%', '50%'],
      'correctIndex': 1,
      'explanation': 'Increase 50 on 200 = 50/200 × 100 = 25%.',
    },
    {
      'id': 'q2',
      'text': 'What is 15% of 640?',
      'options': ['86', '96', '106', '116'],
      'correctIndex': 1,
    },
  ],
};
final note = StudyNote(
  id: 'e1--s1--t1',
  examId: 'e1',
  subjectId: 's1',
  topicId: 't1',
  title: const LocalizedText({'en': 'Percentage'}),
  body: const LocalizedText({
    'en':
        '## Key ideas\n\n- **Per cent** means "out of 100".\n'
        '- x% of N = N × x / 100.\n\n'
        '## Formulas / facts\n\n- % change = (new − old) / old × 100\n\n'
        '## Worked examples\n\n1. 15% of 640 = 640 × 15 / 100 = 96.\n\n'
        '## Memory tips\n\n- 10% = move the decimal one place left.',
  }),
  readMinutes: 7,
  aiGenerated: true,
);

Future<void> shot(WidgetTester t, String name) async {
  await t.pumpAndSettle();
  await expectLater(
    find.byType(MaterialApp).first,
    matchesGoldenFile('shots/$name.png'),
  );
}

void main() {
  setUpAll(loadFonts);

  testWidgets('store screenshots', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 2.75;
    addTearDown(t.view.reset);
    final profiles = FakeUserProfileRepository();
    final now = DateTime(2026, 12, 14);
    String day(int d) {
      final x = now.add(Duration(days: d));
      return '${x.year}-${x.month.toString().padLeft(2, '0')}-'
          '${x.day.toString().padLeft(2, '0')}';
    }

    await pumpApp(
      t,
      signedIn: user,
      profileRepo: profiles,
      now: now,
      study: FakeStudyRepository(notes: {note.id: note}, profiles: profiles),
      content: FakeContentRepository(
        exams: [exam],
        subjects: {
          'e1': [subject],
        },
        sets: {'set1': set1},
        guides: {'e1': guide},
        calendar: {
          'e1': eventsFrom('e1', {
            'examName': {'en': 'OSSC CGL'},
            'events': [
              for (final (type, d, title) in [
                ('lastDate', 6, 'Last date to apply online'),
                ('admitCard', 20, 'Admit card release'),
                ('exam', 34, 'Preliminary exam'),
              ])
                {
                  'type': type,
                  'date': day(d),
                  'title': {'en': title},
                  'sourceUrl': 'https://www.ossc.gov.in/',
                },
            ],
          }),
        },
      ),
    );
    await shot(t, '1_home');
    await t.tap(find.byKey(const Key('plan.topic.t1')));
    await shot(t, '2_notes');
    await t.tap(find.byKey(const Key('topic.test')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('quiz.option.1')));
    await shot(t, '3_practice');
    await t.pageBack();
    await t.pumpAndSettle();
    if (find.byKey(const Key('quiz.leaveConfirm')).evaluate().isNotEmpty) {
      await t.tap(find.byKey(const Key('quiz.leaveConfirm')));
      await t.pumpAndSettle();
    }
    await t.pageBack();
    await t.pumpAndSettle();
    for (final tab in ['practice', 'updates']) {
      await t.tap(find.byKey(Key('nav.$tab')));
      await shot(t, '4_$tab');
    }
  });
}
