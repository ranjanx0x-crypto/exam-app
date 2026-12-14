import 'dart:async';

import 'package:exam_admin/src/data/admin_auth.dart';
import 'package:exam_admin/src/data/admin_repository.dart';
import 'package:exam_admin/src/import_json.dart';
import 'package:exam_admin/src/providers.dart';
import 'package:exam_admin/src/ui/app.dart';
import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class FakeAuth implements AdminAuth {
  FakeAuth(this.session);
  AdminSession? session;
  @override
  Stream<AdminSession?> sessions() => Stream.value(session);
  @override
  Future<void> signIn() async {}
  @override
  Future<void> signOut() async {}
  @override
  Future<void> refresh() async {}
}

/// In-memory store with the same write semantics as Firestore impl.
class FakeRepo implements AdminRepository {
  final exams = <String, Exam>{};
  final subjects = <String, Map<String, Subject>>{};
  final sets = <String, QuestionSet>{};
  final _tick = StreamController<void>.broadcast();

  Stream<T> _live<T>(T Function() read) async* {
    yield read();
    await for (final _ in _tick.stream) {
      yield read();
    }
  }

  @override
  Stream<List<Exam>> watchExams() => _live(
    () => exams.values.toList()..sort((a, b) => a.order.compareTo(b.order)),
  );
  @override
  Future<bool> examExists(String id) async => exams.containsKey(id);
  @override
  Future<void> saveExam(Exam exam) async {
    exams[exam.id] = exam;
    _tick.add(null);
  }

  @override
  Stream<List<Subject>> watchSubjects(String examId) =>
      _live(() => (subjects[examId] ?? {}).values.toList());
  @override
  Future<void> saveSubject(String examId, Subject s) async {
    (subjects[examId] ??= {})[s.id] = s;
    _tick.add(null);
  }

  @override
  Future<void> deleteSubject(String examId, Subject s) async {
    subjects[examId]?.remove(s.id);
    _tick.add(null);
  }

  @override
  Future<QuestionSet?> getSet(String id) async => sets[id];
  @override
  Future<bool> setExists(String id) async => sets.containsKey(id);
  @override
  Future<QuestionSet> saveSet(QuestionSet set, Subject subject) async {
    final saved = QuestionSet.fromMap(set.id, {
      ...set.toMap(),
      'version': (sets[set.id]?.version ?? 0) + 1,
    });
    sets[set.id] = saved;
    await saveSubject(
      set.examId,
      subject.withSetSummary(set.topicId, saved.summary),
    );
    return saved;
  }

  @override
  Future<void> deleteSet(String id, Subject subject, String examId) async {
    sets.remove(id);
  }
}

Future<FakeRepo> pump(WidgetTester tester, AdminSession? session) async {
  tester.view.physicalSize = const Size(1400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repo = FakeRepo();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        adminAuthProvider.overrideWithValue(FakeAuth(session)),
        adminRepositoryProvider.overrideWithValue(repo),
      ],
      child: const AdminApp(),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

const admin = AdminSession(uid: 'a1', email: 'a@x.com', isAdmin: true);

void main() {
  group('parseQuestionsJson', () {
    test('accepts array or wrapper, generates ids, rejects bad items', () {
      final r = parseQuestionsJson('''
        {"questions": [
          {"text": "Capital of Odisha?", "options": ["Cuttack", "Bhubaneswar"], "correctIndex": 1},
          {"text": "Bad", "options": ["A"], "correctIndex": 0},
          "nope"
        ]}''');
      expect(r.questions, hasLength(1));
      expect(r.questions.single.id, 'q1');
      expect(r.errors, hasLength(2));
      expect(r.ok, isFalse);
    });
    test('invalid JSON and wrong shapes', () {
      expect(
        parseQuestionsJson('{oops').errors.single,
        startsWith('Not valid JSON'),
      );
      expect(parseQuestionsJson('{"a":1}').errors.single, contains('array'));
      expect(parseQuestionsJson('[]').errors, contains('No questions found'));
    });
    test('duplicate ids rejected', () {
      final r = parseQuestionsJson(
        '[{"id":"x","text":"A?","options":["1","2"],"correctIndex":0},'
        '{"id":"x","text":"B?","options":["1","2"],"correctIndex":1}]',
      );
      expect(r.questions, hasLength(1));
      expect(r.errors.single, contains('duplicate'));
    });
  });

  testWidgets('signed out shows sign-in; non-admin is blocked', (tester) async {
    await pump(tester, null);
    expect(find.byKey(const Key('admin.signIn')), findsOneWidget);

    await pump(
      tester,
      const AdminSession(uid: 'u9', email: 'u@x.com', isAdmin: false),
    );
    expect(find.byKey(const Key('admin.notAdmin')), findsOneWidget);
    expect(find.textContaining('u9'), findsOneWidget);
  });

  testWidgets('admin creates an exam; id is validated', (tester) async {
    final repo = await pump(tester, admin);
    await tester.tap(find.byKey(const Key('exams.new')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('exam.id')), 'Bad Id');
    await tester.tap(find.byKey(const Key('exam.save')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Lowercase letters'), findsOneWidget);
    expect(find.text('English is required'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('exam.id')), 'ossc-cgl');
    await tester.enterText(find.byKey(const Key('exam.name.en')), 'OSSC CGL');
    await tester.enterText(
      find.byKey(const Key('exam.name.or')),
      'ଓଏସଏସସି ସିଜିଏଲ',
    );
    await tester.tap(find.byKey(const Key('exam.save')));
    await tester.pumpAndSettle();

    final e = repo.exams['ossc-cgl']!;
    expect(e.name.resolve('or'), 'ଓଏସଏସସି ସିଜିଏଲ');
    expect(e.category, ExamCategory.odishaState);
    expect(e.published, isFalse);
    expect(find.byKey(const Key('exams.item.ossc-cgl')), findsOneWidget);
  });

  testWidgets('admin builds subject, topic and a validated question set', (
    tester,
  ) async {
    final repo = await pump(tester, admin);
    await repo.saveExam(
      const Exam(
        id: 'e1',
        name: LocalizedText({'en': 'Exam'}),
        description: LocalizedText({'en': ''}),
        order: 1,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('exams.item.e1')));
    await tester.pumpAndSettle();

    // Subject.
    await tester.tap(find.byKey(const Key('subjects.new')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('item.id')), 'gk');
    await tester.enterText(
      find.byKey(const Key('item.name.en')),
      'General Knowledge',
    );
    await tester.tap(find.byKey(const Key('item.save')));
    await tester.pumpAndSettle();

    // Topic.
    await tester.tap(find.byKey(const Key('subject.gk.addTopic')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('item.id')), 'odisha-history');
    await tester.enterText(
      find.byKey(const Key('item.name.en')),
      'Odisha history',
    );
    await tester.tap(find.byKey(const Key('item.save')));
    await tester.pumpAndSettle();
    expect(repo.subjects['e1']!['gk']!.topics.single.id, 'odisha-history');

    // Question set: first save fails validation (empty question).
    await tester.tap(find.byKey(const Key('topic.odisha-history.newSet')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('set.id')), 'oh-1');
    await tester.enterText(
      find.byKey(const Key('set.title.en')),
      'Odisha history 1',
    );
    await tester.tap(find.byKey(const Key('set.save')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Question 1'), findsWidgets);
    expect(repo.sets, isEmpty);

    await tester.enterText(find.byKey(const Key('q.0.text')), 'Test question?');
    for (var o = 0; o < 4; o++) {
      await tester.enterText(find.byKey(Key('q.0.opt.$o')), 'Option $o');
    }
    await tester.tap(find.byKey(const Key('q.0.correct.2')));
    await tester.tap(find.byKey(const Key('set.published')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('set.save')));
    await tester.pumpAndSettle();

    final saved = repo.sets['oh-1']!;
    expect(saved.version, 1);
    expect(saved.published, isTrue);
    expect(saved.questions.single.correctIndex, 2);
    final summary = repo.subjects['e1']!['gk']!.topics.single.sets.single;
    expect(summary.questionCount, 1);
    expect(find.byKey(const Key('set.oh-1')), findsOneWidget);
  });
}
