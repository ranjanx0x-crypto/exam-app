import 'dart:convert';
import 'dart:io';

import 'package:exam_app/src/features/auth/data/user_profile_repository.dart';
import 'package:exam_app/src/features/listen/speaker.dart';
import 'package:exam_app/src/features/pdf/pdf_files.dart';
import 'package:exam_core/exam_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'content_flow_test.dart' show content, exam, subject, user;
import 'helpers/fakes.dart';
import 'study_flow_test.dart' show note;
import 'widget_test.dart' show pumpApp;

class FakeSpeaker implements Speaker {
  FakeSpeaker({this.voices = const {'en', 'or'}});
  final Set<String> voices;
  final List<String> spoken = [];
  bool awake = false;

  @override
  Future<bool> setLanguage(String language) async => voices.contains(language);
  @override
  Future<void> setSpeed(double speed) async {}
  @override
  Future<void> speak(String text) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    spoken.add(text);
  }

  @override
  Future<void> stop() async {}
  @override
  Future<void> keepAwake(bool on) async => awake = on;
}

class FailingPdfFiles implements PdfFiles {
  final List<String> asked = [];
  @override
  Future<String> fetch(String url, {void Function(double?)? onProgress}) async {
    asked.add(url);
    throw const NotAPdf();
  }
}

Future<void> openRoute(WidgetTester tester, String route) async {
  GoRouter.of(tester.element(find.byType(Scaffold).first)).push(route);
  await tester.pumpAndSettle();
}

void main() {
  test('only official https sites open in the PDF viewer', () {
    expect(isOfficialPdfUrl('https://www.ossc.gov.in/a.pdf'), isTrue);
    expect(isOfficialPdfUrl('http://www.ossc.gov.in/a.pdf'), isFalse);
    expect(isOfficialPdfUrl('https://evilgov.in/a.pdf'), isFalse);
    expect(isOfficialPdfUrl('https://gov.in.example.com/a.pdf'), isFalse);
    const drive = 'https://drive.google.com/uc?export=download&id=';
    const id = '1xLmQMhp51OofT_dFkM0LXEsiZhyWYOEz';
    expect(isPaperCopyUrl('$drive$id'), isTrue);
    expect(isPaperCopyUrl('$drive$id&x=https://a.com'), isFalse);
    expect(isPaperCopyUrl('https://drive.google.com.a.com/uc?id=$id'), isFalse);
    const own =
        'https://raw.githubusercontent.com/ranjanx0x-crypto/exam-app/main/content/papers-pdf/';
    expect(isRetypedPaperUrl('${own}ossc-cgl-2024-prelims.pdf'), isTrue);
    expect(isRetypedPaperUrl('$own../../x.pdf'), isFalse);
    expect(
      isRetypedPaperUrl(
        'https://raw.githubusercontent.com/a/b/main/content/papers-pdf/x-y.pdf',
      ),
      isFalse,
    );
  });

  test('board notices behind a button: right button, all form fields', () {
    const page =
        '<input type="hidden" name="__VIEWSTATE" id="v" value="a&amp;b" />'
        '<p>Notice One</p><a href="javascript:__doPostBack(&#39;x\$one&#39;,&#39;&#39;)">View Pdf</a>'
        '<a href="javascript:__doPostBack(&#39;x\$two&#39;,&#39;&#39;)">Notice Two</a>'
        '<a href="javascript:__doPostBack(&#39;x\$three&#39;,&#39;&#39;)">Three</a>';
    expect(boardPdfForm(page, 'Notice One'), {
      '__VIEWSTATE': 'a&b',
      '__EVENTTARGET': r'x$one',
      '__EVENTARGUMENT': '',
    });
    expect(boardPdfForm(page, 'Notice Two')!['__EVENTTARGET'], r'x$two');
    expect(boardPdfForm(page, 'Missing'), isNull);
  });

  testWidgets('listen: lesson then questions, pause stops the voice', (
    tester,
  ) async {
    final speaker = FakeSpeaker();
    await pumpApp(
      tester,
      signedIn: user,
      content: content(),
      study: FakeStudyRepository(notes: {note.id: note}),
      speaker: speaker,
    );
    await openRoute(tester, '/listen/e1');
    await tester.tap(find.byKey(const Key('listen.play')));
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(speaker.awake, isTrue);
    expect(speaker.spoken.first, 'Topic One');
    // Pause: nothing more is spoken.
    await tester.tap(find.byKey(const Key('listen.play')));
    await tester.pump(const Duration(seconds: 2));
    final n = speaker.spoken.length;
    await tester.pump(const Duration(seconds: 10));
    expect(speaker.spoken, hasLength(n));
    expect(speaker.awake, isFalse);
    // Resume and play to the end.
    await tester.tap(find.byKey(const Key('listen.play')));
    for (var i = 0; i < 80; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(speaker.spoken, contains('Per cent means out of 100.'));
    expect(speaker.spoken, contains('Answer: A. Yes.'));
    expect(speaker.spoken, contains('Answer: B. Two.'));
    expect(find.byKey(const Key('listen.message')), findsOneWidget);
    expect(speaker.awake, isFalse);
  });

  testWidgets('listen: missing voice is explained', (tester) async {
    await pumpApp(
      tester,
      signedIn: user,
      content: content(),
      speaker: FakeSpeaker(voices: {}),
    );
    await openRoute(tester, '/listen/e1?topic=t1');
    await tester.tap(find.byKey(const Key('listen.play')));
    await tester.pumpAndSettle();
    expect(find.textContaining('no voice for this language'), findsOneWidget);
  });

  testWidgets('home: exam tile, six buttons; set has a start button', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: user, content: content());
    for (final id in [
      'lessons',
      'listen',
      'mock',
      'topics',
      'papers',
      'updates',
    ]) {
      expect(find.byKey(Key('home.action.$id')), findsOneWidget);
    }
    expect(find.byKey(const Key('home.exam.e1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('home.action.lessons')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('learn.topic.t1')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Start full test'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Start full test'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 2'), findsOneWidget);
  });

  testWidgets('update: brief, PDF inside the app, Apply button', (
    tester,
  ) async {
    final files = FailingPdfFiles();
    final events = eventsFrom('e1', {
      'examName': {'en': 'Exam One'},
      'events': [
        {
          'type': 'lastDate',
          'date': '2026-12-20',
          'title': {'en': 'Apply online closes'},
          'sourceUrl': 'https://ossc.gov.in/',
          'brief': {'en': 'Graduates can apply.'},
          'pdfUrl': 'https://ossc.gov.in/advt.pdf',
          'applyUrl': 'https://ossc.gov.in/apply',
        },
      ],
    });
    await pumpApp(
      tester,
      signedIn: user,
      pdfFiles: files,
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
    await tester.tap(find.byKey(const Key('updates.event.0')));
    await tester.pumpAndSettle();
    expect(find.text('Graduates can apply.'), findsOneWidget);
    expect(find.byKey(const Key('update.apply')), findsOneWidget);
    await tester.tap(find.byKey(const Key('update.pdf')));
    await tester.pumpAndSettle();
    expect(files.asked, ['https://ossc.gov.in/advt.pdf']);
    // A dead link is explained instead of a blank page.
    expect(find.byKey(const Key('pdf.failed')), findsOneWidget);
  });

  testWidgets('lesson: read page by page', (tester) async {
    final paged = StudyNote(
      id: note.id,
      examId: 'e1',
      subjectId: 's1',
      topicId: 't1',
      title: note.title,
      body: const LocalizedText({
        'en': '# What it is\n\nStart here.\n\n# Key takeaways\n\n- Remember.',
      }),
      readMinutes: 9,
      aiGenerated: true,
    );
    await pumpApp(
      tester,
      signedIn: user,
      content: content(),
      study: FakeStudyRepository(notes: {note.id: paged}),
    );
    await openRoute(tester, '/topic/e1/s1/t1');
    expect(find.text('Page 1 of 2'), findsOneWidget);
    expect(find.text('Start here.', findRichText: true), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('topic.pageNext')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('topic.pageNext')));
    await tester.pumpAndSettle();
    expect(find.text('Key takeaways'), findsOneWidget);
    expect(find.byKey(const Key('topic.pageNext')), findsNothing);
  });

  testWidgets('a full lesson opens with all its pages in both languages', (
    tester,
  ) async {
    // The lesson that is live for OSSC CGL.
    const examId = 'ossc-combined-graduate-level-cgl-examination';
    final live = jsonDecode(
      File('../content/lessons/auto/profit-and-loss.json').readAsStringSync(),
    ) as Map<String, Object?>;
    final en = live['en']! as String, or = live['or']! as String;
    final pages = lessonPages(en), pagesOr = lessonPages(or);
    expect(pagesOr, hasLength(pages.length));
    final id = topicKey(examId, 's1', 'profit-and-loss');
    const name = LocalizedText({'en': 'Profit and Loss', 'or': 'ଲାଭ ଓ କ୍ଷତି'});
    Topic topic(String id, LocalizedText name, int pages) =>
        Topic(id: id, name: name, sets: const [], lessonPages: pages);
    await pumpApp(
      tester,
      signedIn: user,
      profileRepo: FakeUserProfileRepository(
        profile: const UserProfile(
          birthDate: '2000-01-01',
          ageGroup: 'adult',
          goalExams: [examId],
          dailyMinutes: 30,
        ),
      ),
      content: FakeContentRepository(
        exams: [
          Exam(
            id: examId,
            name: exam.name,
            description: exam.description,
            order: 1,
            category: ExamCategory.odishaState,
          ),
        ],
        subjects: {
          examId: [
            Subject(
              id: 's1',
              name: const LocalizedText({'en': 'Arithmetic'}),
              order: 1,
              topics: [
                topic('ages', const LocalizedText({'en': 'Ages'}), 0),
                topic('profit-and-loss', name, pages.length),
              ],
            ),
          ],
        },
      ),
      study: FakeStudyRepository(
        notes: {
          id: StudyNote(
            id: id,
            examId: examId,
            subjectId: 's1',
            topicId: 'profit-and-loss',
            title: name,
            body: LocalizedText({'en': en, 'or': or}),
            readMinutes: 20,
          ),
        },
      ),
    );
    await tester.tap(find.byKey(const Key('nav.learn')));
    await tester.pumpAndSettle();
    // Full lessons come first and say so.
    final full = find.byKey(const Key('learn.topic.profit-and-loss'));
    final short = find.byKey(const Key('learn.topic.ages'));
    expect(find.text('Full lesson · ${pages.length} pages'), findsOneWidget);
    expect(find.text('Short notes · full lesson coming'), findsOneWidget);
    expect(tester.getTopLeft(full).dy, lessThan(tester.getTopLeft(short).dy));
    await tester.tap(full);
    await tester.pumpAndSettle();
    for (var i = 0; i < pages.length; i++) {
      expect(find.text('Page ${i + 1} of ${pages.length}'), findsOneWidget);
      expect(find.text(pages[i].title!), findsWidgets);
      if (i < pages.length - 1) {
        // Always on screen, without scrolling.
        await tester.tap(find.byKey(const Key('topic.pageNext')));
        await tester.pumpAndSettle();
      }
    }
    expect(find.byKey(const Key('topic.pageNext')), findsNothing);
    expect(find.byKey(const Key('topic.markRead')), findsOneWidget);
    // Any page can be opened from the list.
    await tester.tap(find.byKey(const Key('topic.page')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('topic.goPage.2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('topic.goPage.2')));
    await tester.pumpAndSettle();
    expect(find.text('Page 3 of ${pages.length}'), findsOneWidget);
    GoRouter.of(tester.element(find.byType(Scaffold).last)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav.me')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ଓଡ଼ିଆ'));
    await tester.pumpAndSettle();
    await openRoute(tester, '/topic/$examId/s1/profit-and-loss');
    expect(find.text('ପୃଷ୍ଠା 1 / ${pages.length}'), findsOneWidget);
    expect(find.text(pagesOr.first.title!), findsWidgets);
  });
}
