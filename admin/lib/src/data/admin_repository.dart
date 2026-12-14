import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:exam_core/exam_core.dart';

/// Content editing for admins. Firestore rules allow these writes only for
/// accounts with the `admin` custom claim.
abstract interface class AdminRepository {
  Stream<List<Exam>> watchExams();
  Future<bool> examExists(String id);
  Future<void> saveExam(Exam exam);

  Stream<List<Subject>> watchSubjects(String examId);
  Future<void> saveSubject(String examId, Subject subject);
  Future<void> deleteSubject(String examId, Subject subject);

  Future<QuestionSet?> getSet(String setId);
  Future<bool> setExists(String setId);

  /// Writes the set (version + 1) and its summary in the subject, atomically.
  Future<QuestionSet> saveSet(QuestionSet set, Subject subject);
  Future<void> deleteSet(String setId, Subject subject, String examId);
}

class FirestoreAdminRepository implements AdminRepository {
  FirestoreAdminRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _exams =>
      _db.collection('exams');
  CollectionReference<Map<String, dynamic>> _subjects(String examId) =>
      _exams.doc(examId).collection('subjects');
  CollectionReference<Map<String, dynamic>> get _sets =>
      _db.collection('questionSets');

  @override
  Stream<List<Exam>> watchExams() => _exams
      .orderBy('order')
      .snapshots()
      .map((s) => [for (final d in s.docs) Exam.fromMap(d.id, d.data())]);

  @override
  Future<bool> examExists(String id) async =>
      (await _exams.doc(id).get()).exists;

  @override
  Future<void> saveExam(Exam exam) => _exams.doc(exam.id).set({
    ...exam.toMap(),
    'updatedAt': FieldValue.serverTimestamp(),
  });

  @override
  Stream<List<Subject>> watchSubjects(String examId) => _subjects(examId)
      .orderBy('order')
      .snapshots()
      .map((s) => [for (final d in s.docs) Subject.fromMap(d.id, d.data())]);

  @override
  Future<void> saveSubject(String examId, Subject subject) =>
      _subjects(examId)
          .doc(subject.id)
          .set({...subject.toMap(), 'updatedAt': FieldValue.serverTimestamp()});

  @override
  Future<void> deleteSubject(String examId, Subject subject) {
    if (subject.topics.any((t) => t.sets.isNotEmpty)) {
      throw StateError('Delete its question sets first');
    }
    return _subjects(examId).doc(subject.id).delete();
  }

  @override
  Future<QuestionSet?> getSet(String setId) async {
    final d = await _sets.doc(setId).get();
    return d.data() == null ? null : QuestionSet.fromMap(d.id, d.data()!);
  }

  @override
  Future<bool> setExists(String setId) async =>
      (await _sets.doc(setId).get()).exists;

  @override
  Future<QuestionSet> saveSet(QuestionSet set, Subject subject) async {
    final existing = await _sets.doc(set.id).get();
    final prevVersion = (existing.data()?['version'] as num?)?.toInt() ?? 0;
    final saved = QuestionSet(
      id: set.id,
      examId: set.examId,
      subjectId: set.subjectId,
      topicId: set.topicId,
      title: set.title,
      language: set.language,
      version: prevVersion + 1,
      premium: set.premium,
      published: set.published,
      questions: set.questions,
    );
    // Same validation as the app before anything is written.
    QuestionSet.fromMap(saved.id, saved.toMap());
    final updatedSubject = subject.withSetSummary(set.topicId, saved.summary);
    final batch = _db.batch()
      ..set(_sets.doc(saved.id), {
        ...saved.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      })
      ..set(_subjects(set.examId).doc(subject.id), {
        ...updatedSubject.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    await batch.commit();
    return saved;
  }

  @override
  Future<void> deleteSet(String setId, Subject subject, String examId) async {
    final updated = subject.copyWith(
      topics: [
        for (final t in subject.topics)
          t.copyWith(
            sets: [
              for (final s in t.sets)
                if (s.id != setId) s,
            ],
          ),
      ],
    );
    final batch = _db.batch()
      ..delete(_sets.doc(setId))
      ..set(_subjects(examId).doc(subject.id), {
        ...updated.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    await batch.commit();
  }
}
