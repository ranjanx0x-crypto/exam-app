import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'src/config.dart';
import 'src/data/admin_auth.dart';
import 'src/data/admin_repository.dart';
import 'src/providers.dart';
import 'src/ui/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final options = firebaseOptionsFromEnvironment();
  if (options == null) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: Text(
              'Firebase config missing. Build with '
              '--dart-define-from-file=env/firebase.dev.json',
            ),
          ),
        ),
      ),
    );
    return;
  }
  await Firebase.initializeApp(options: options);
  runApp(
    ProviderScope(
      overrides: [
        adminAuthProvider.overrideWithValue(
          FirebaseAdminAuth(FirebaseAuth.instance),
        ),
        adminRepositoryProvider.overrideWithValue(
          FirestoreAdminRepository(FirebaseFirestore.instance),
        ),
      ],
      child: const AdminApp(),
    ),
  );
}
