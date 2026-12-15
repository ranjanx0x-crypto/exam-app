import 'package:cloud_firestore/cloud_firestore.dart';

import 'auth_repository.dart';

/// Onboarding and study state of a profile (users/{uid}).
class UserProfile {
  const UserProfile({
    this.birthDate,
    this.ageGroup,
    this.parentConsent,
    this.goalExams = const [],
    this.dailyMinutes,
    this.streakDays = 0,
    this.lastStudyDate,
  });

  /// ISO date `YYYY-MM-DD`, set once.
  final String? birthDate;

  /// 'adult' or 'minor'.
  final String? ageGroup;

  /// For minors: 'pending_verification' (client) or 'verified' (server, later).
  final String? parentConsent;

  bool get needsAge => birthDate == null || ageGroup == null;
  bool get isMinor => ageGroup == 'minor';
  bool get needsParentConsent => isMinor && parentConsent == null;

  /// Exam ids the student prepares for ("What are you preparing for?").
  final List<String> goalExams;

  /// 30, 60 or 90.
  final int? dailyMinutes;
  final int streakDays;

  /// `YYYY-MM-DD` of the last day a plan step was finished.
  final String? lastStudyDate;

  bool get needsGoals => goalExams.isEmpty;

  static UserProfile fromMap(Map<String, Object?> m) => UserProfile(
    birthDate: m['birthDate'] as String?,
    ageGroup: m['ageGroup'] as String?,
    parentConsent: m['parentConsent'] as String?,
    goalExams: [
      for (final e in (m['goalExams'] as List?) ?? const [])
        if (e is String) e,
    ],
    dailyMinutes: (m['dailyMinutes'] as num?)?.toInt(),
    streakDays: (m['streakDays'] as num?)?.toInt() ?? 0,
    lastStudyDate: m['lastStudyDate'] as String?,
  );

  UserProfile copyWith({
    String? parentConsent,
    List<String>? goalExams,
    int? dailyMinutes,
    int? streakDays,
    String? lastStudyDate,
  }) => UserProfile(
    birthDate: birthDate,
    ageGroup: ageGroup,
    parentConsent: parentConsent ?? this.parentConsent,
    goalExams: goalExams ?? this.goalExams,
    dailyMinutes: dailyMinutes ?? this.dailyMinutes,
    streakDays: streakDays ?? this.streakDays,
    lastStudyDate: lastStudyDate ?? this.lastStudyDate,
  );
}

/// Parent/guardian declaration for a minor (consents/{uid}).
class ParentConsent {
  const ParentConsent({
    required this.parentName,
    required this.relationship,
    required this.parentEmail,
  });

  final String parentName;

  /// 'parent' or 'guardian'.
  final String relationship;
  final String parentEmail;
}

/// Age in whole years on [today].
int ageOn(DateTime birth, DateTime today) {
  var age = today.year - birth.year;
  if (today.month < birth.month ||
      (today.month == birth.month && today.day < birth.day)) {
    age--;
  }
  return age;
}

String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// Keeps `users/{uid}` in step with the signed-in account.
///
/// Field set must match `firebase/firestore.rules` (match /users/{uid}).
abstract interface class UserProfileRepository {
  Future<void> ensureProfile(AuthUser user, {required String languageCode});

  /// Null while the document does not exist.
  Stream<UserProfile?> watchProfile(String uid);

  /// Records the birth date once; returns the age group written.
  Future<String> saveBirthDate(
    String uid,
    DateTime birthDate, {
    DateTime? today,
  });

  Future<void> saveParentConsent(String uid, ParentConsent consent);

  /// 1–10 exam ids; minutes 30, 60 or 90.
  Future<void> saveGoals(
    String uid, {
    required List<String> examIds,
    required int dailyMinutes,
  });

  /// Asks for the account and all its data to be deleted (within 7 days,
  /// by the owner's daily run). Play policy.
  Future<void> requestDeletion(String uid);
}

class FirestoreUserProfileRepository implements UserProfileRepository {
  FirestoreUserProfileRepository(this._db);

  final FirebaseFirestore _db;

  static const collection = 'users';

  @override
  Future<void> requestDeletion(String uid) => _db
      .collection('deletionRequests')
      .doc(uid)
      .set({'requestedAt': FieldValue.serverTimestamp()});

  DocumentReference<Map<String, dynamic>> _doc(String uid) =>
      _db.collection(collection).doc(uid);

  @override
  Future<void> ensureProfile(
    AuthUser user, {
    required String languageCode,
  }) async {
    final ref = _doc(user.uid);
    final snap = await ref.get();
    final common = <String, Object?>{
      'displayName': user.displayName ?? '',
      'email': user.email ?? '',
      'photoUrl': user.photoUrl ?? '',
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (snap.exists) {
      await ref.update(common);
    } else {
      await ref.set({
        ...common,
        'language': languageCode,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  @override
  Stream<UserProfile?> watchProfile(String uid) =>
      _doc(uid)
          .snapshots()
          .map((s) => s.data() == null ? null : UserProfile.fromMap(s.data()!));

  @override
  Future<String> saveBirthDate(
    String uid,
    DateTime birthDate, {
    DateTime? today,
  }) async {
    final group = ageOn(birthDate, today ?? DateTime.now()) >= 18
        ? 'adult'
        : 'minor';
    await _doc(uid).update({
      'birthDate': isoDate(birthDate),
      'ageGroup': group,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return group;
  }

  @override
  Future<void> saveParentConsent(String uid, ParentConsent c) async {
    final batch = _db.batch()
      ..set(_db.collection('consents').doc(uid), {
        'parentName': c.parentName,
        'relationship': c.relationship,
        'parentEmail': c.parentEmail,
        'method': 'self_declared',
        'status': 'pending_verification',
        'declaredAt': FieldValue.serverTimestamp(),
      })
      ..update(_doc(uid), {
        'parentConsent': 'pending_verification',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    await batch.commit();
  }

  @override
  Future<void> saveGoals(
    String uid, {
    required List<String> examIds,
    required int dailyMinutes,
  }) => _doc(uid).update({
    'goalExams': examIds,
    'dailyMinutes': dailyMinutes,
    'updatedAt': FieldValue.serverTimestamp(),
  });
}

/// No backend: nothing to store, no gate.
class NoopUserProfileRepository implements UserProfileRepository {
  const NoopUserProfileRepository();

  @override
  Future<void> requestDeletion(String uid) async =>
      throw StateError('Server not configured');

  @override
  Future<void> ensureProfile(
    AuthUser user, {
    required String languageCode,
  }) async {}

  @override
  Stream<UserProfile?> watchProfile(String uid) => Stream.value(null);

  @override
  Future<String> saveBirthDate(
    String uid,
    DateTime birthDate, {
    DateTime? today,
  }) async => throw StateError('Server not configured');

  @override
  Future<void> saveParentConsent(String uid, ParentConsent consent) async =>
      throw StateError('Server not configured');

  @override
  Future<void> saveGoals(
    String uid, {
    required List<String> examIds,
    required int dailyMinutes,
  }) async => throw StateError('Server not configured');
}
