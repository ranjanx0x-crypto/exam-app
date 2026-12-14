import 'package:exam_app/src/bootstrap/backend_status.dart';
import 'package:exam_app/src/bootstrap/firebase_env.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const full = {
    FirebaseEnv.keyApiKey: 'k',
    FirebaseEnv.keyAppId: 'a',
    FirebaseEnv.keyProjectId: 'p',
    FirebaseEnv.keyMessagingSenderId: 's',
  };

  group('FirebaseEnv', () {
    test('empty map reports all required keys missing', () {
      final env = FirebaseEnv.fromMap(const {});
      expect(env.isComplete, isFalse);
      expect(env.missingKeys, hasLength(4));
      expect(env.toOptions, throwsStateError);
    });

    test('whitespace-only values count as missing', () {
      final env = FirebaseEnv.fromMap({...full, FirebaseEnv.keyAppId: '  '});
      expect(env.missingKeys, [FirebaseEnv.keyAppId]);
    });

    test('complete map builds options; empty bucket becomes null', () {
      final o = FirebaseEnv.fromMap(full).toOptions();
      expect(o.projectId, 'p');
      expect(o.storageBucket, isNull);
    });

    test('no defines in test build means not configured', () {
      expect(FirebaseEnv.fromEnvironment().isComplete, isFalse);
    });
  });

  group('initBackend', () {
    test('incomplete config never calls the initializer', () async {
      var called = false;
      final s = await initBackend(
        FirebaseEnv.fromMap(const {}),
        initializer: (_) async => called = true,
      );
      expect(called, isFalse);
      expect(s, isA<BackendNotConfigured>());
    });

    test('success returns ready with project id', () async {
      final s = await initBackend(
        FirebaseEnv.fromMap(full),
        initializer: (_) async {},
      );
      expect(s, isA<BackendReady>().having((r) => r.projectId, 'id', 'p'));
    });

    test('initializer error returns failed', () async {
      final s = await initBackend(
        FirebaseEnv.fromMap(full),
        initializer: (_) async => throw Exception('boom'),
      );
      expect(s, isA<BackendFailed>());
    });
  });
}
