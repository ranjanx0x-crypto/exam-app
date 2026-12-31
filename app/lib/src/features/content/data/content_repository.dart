import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:exam_core/exam_core.dart';

/// Read access to published exam content.
abstract interface class ContentRepository {
  /// Published exams, ordered by `order`.
  Stream<List<Exam>> watchExams();

  Future<Exam?> getExam(String examId);

  /// Subjects of a published exam, ordered by `order`.
  Future<List<Subject>> getSubjects(String examId);

  /// Throws [ContentAccessDenied] for premium sets without entitlement,
  /// [ContentNotFound] if missing/unpublished, [FormatException] for bad data.
  Future<QuestionSet> getQuestionSet(String setId);

  /// Published guide of an exam, or null if none yet.
  Future<ExamGuide?> getGuide(String examId);

  /// All published free question sets of an exam (the mock-test bank).
  /// Sets that fail validation are skipped.
  Future<List<QuestionSet>> getBank(String examId);

  /// Official previous-paper links of an exam, or null if none yet.
  Future<PyqIndex?> getPyq(String examId);

  /// Official key dates of an exam (empty if none yet).
  Future<List<ExamEvent>> getCalendar(String examId);

  /// Newest days of current affairs and daily GK, newest first.
  Future<List<GkDay>> getGkDays({int limit = 60});

  /// Chapters of the Odisha GK book, in order.
  Future<List<GkChapter>> getOdishaGk();
}

class ContentNotFound implements Exception {
  const ContentNotFound(this.path);
  final String path;
  @override
  String toString() => 'ContentNotFound($path)';
}

class ContentAccessDenied implements Exception {
  const ContentAccessDenied(this.path);
  final String path;
  @override
  String toString() => 'ContentAccessDenied($path)';
}

class FirestoreContentRepository implements ContentRepository {
  FirestoreContentRepository(this._db);

  final FirebaseFirestore _db;

  @override
  Stream<List<Exam>> watchExams() => _db
      .collection('exams')
      .where('published', isEqualTo: true)
      .orderBy('order')
      .snapshots()
      .map((s) => [for (final d in s.docs) Exam.fromMap(d.id, d.data())]);

  @override
  Future<Exam?> getExam(String examId) async {
    try {
      final d = await _db.collection('exams').doc(examId).get();
      final data = d.data();
      return data == null ? null : Exam.fromMap(d.id, data);
    } on FirebaseException catch (e) {
      // Unpublished exams are not readable: treat as missing.
      if (e.code == 'permission-denied') return null;
      rethrow;
    }
  }

  @override
  Future<List<Subject>> getSubjects(String examId) async {
    final s = await _db
        .collection('exams')
        .doc(examId)
        .collection('subjects')
        .orderBy('order')
        .get();
    return [for (final d in s.docs) Subject.fromMap(d.id, d.data())];
  }

  @override
  Future<QuestionSet> getQuestionSet(String setId) async {
    final path = 'questionSets/$setId';
    try {
      final d = await _db.collection('questionSets').doc(setId).get();
      final data = d.data();
      if (data == null) throw ContentNotFound(path);
      return QuestionSet.fromMap(d.id, data);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw ContentAccessDenied(path);
      rethrow;
    }
  }

  @override
  Future<ExamGuide?> getGuide(String examId) async {
    try {
      final d = await _db.collection('examGuides').doc(examId).get();
      final data = d.data();
      return data == null ? null : ExamGuide.fromMap(examId, data);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return null;
      rethrow;
    }
  }

  @override
  Future<List<QuestionSet>> getBank(String examId) async {
    final s = await _db
        .collection('questionSets')
        .where('examId', isEqualTo: examId)
        .where('published', isEqualTo: true)
        .where('premium', isEqualTo: false)
        .get();
    return [
      for (final d in s.docs)
        if (_tryParse(d.id, d.data()) case final QuestionSet set) set,
    ];
  }

  @override
  Future<PyqIndex?> getPyq(String examId) async {
    try {
      final d = await _db.collection('pyq').doc(examId).get();
      final data = d.data();
      return data == null ? null : PyqIndex.fromMap(examId, data);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return null;
      rethrow;
    }
  }

  @override
  Future<List<ExamEvent>> getCalendar(String examId) async {
    try {
      final d = await _db.collection('examCalendar').doc(examId).get();
      final data = d.data();
      return data == null ? const [] : eventsFrom(examId, data);
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') return const [];
      rethrow;
    }
  }

  @override
  Future<List<GkDay>> getGkDays({int limit = 60}) async {
    final s = await _db
        .collection('gkDaily')
        .where('published', isEqualTo: true)
        .orderBy('date', descending: true)
        .limit(limit)
        .get();
    return [for (final d in s.docs) ?GkDay.tryParse(d.data())];
  }

  @override
  Future<List<GkChapter>> getOdishaGk() async {
    final s = await _db
        .collection('gkLibrary')
        .where('published', isEqualTo: true)
        .get();
    return [for (final d in s.docs) ?GkChapter.tryParse(d.id, d.data())]
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  static QuestionSet? _tryParse(String id, Map<String, Object?> m) {
    try {
      return QuestionSet.fromMap(id, m);
    } on FormatException {
      return null;
    }
  }
}

/// No backend configured: no content, stated plainly by the UI.
class UnavailableContentRepository implements ContentRepository {
  const UnavailableContentRepository();

  @override
  Stream<List<Exam>> watchExams() => Stream.value(const []);

  @override
  Future<Exam?> getExam(String examId) async => null;

  @override
  Future<List<Subject>> getSubjects(String examId) async => const [];

  @override
  Future<QuestionSet> getQuestionSet(String setId) async =>
      throw ContentNotFound('questionSets/$setId');

  @override
  Future<ExamGuide?> getGuide(String examId) async => null;

  @override
  Future<List<QuestionSet>> getBank(String examId) async => const [];

  @override
  Future<PyqIndex?> getPyq(String examId) async => null;

  @override
  Future<List<ExamEvent>> getCalendar(String examId) async => const [];

  @override
  Future<List<GkDay>> getGkDays({int limit = 60}) async => const [];

  @override
  Future<List<GkChapter>> getOdishaGk() async => const [];
}
