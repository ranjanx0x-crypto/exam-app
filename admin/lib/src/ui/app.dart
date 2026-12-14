import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers.dart';
import 'exams_page.dart';

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Pariksha Sathi admin',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E5AA8)),
      useMaterial3: true,
    ),
    debugShowCheckedModeBanner: false,
    home: const AdminGate(),
  );
}

/// Signed out -> sign-in; signed in without admin claim -> explanation;
/// admin -> content editor.
class AdminGate extends ConsumerWidget {
  const AdminGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(adminAuthProvider);
    return switch (ref.watch(sessionProvider)) {
      AsyncData(value: null) => Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Pariksha Sathi admin',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('admin.signIn'),
                onPressed: () async {
                  try {
                    await auth.signIn();
                  } catch (e) {
                    if (context.mounted) showSignInError(context, e);
                  }
                },
                icon: const Icon(Icons.login),
                label: const Text('Sign in with Google'),
              ),
            ],
          ),
        ),
      ),
      AsyncData(:final value?) when !value.isAdmin => Scaffold(
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 48),
                const SizedBox(height: 12),
                Text(
                  'This account is not an admin.',
                  key: const Key('admin.notAdmin'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text('Signed in as ${value.email}'),
                SelectableText('User id: ${value.uid}'),
                const SizedBox(height: 8),
                const Text(
                  'The project owner grants admin rights with '
                  '`node tools/set-admin.mjs <user id>`, then press Refresh.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OutlinedButton(
                      onPressed: auth.refresh,
                      child: const Text('Refresh'),
                    ),
                    const SizedBox(width: 12),
                    TextButton(
                      onPressed: auth.signOut,
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      AsyncData() => const ExamsPage(),
      AsyncError(:final error) => Scaffold(
        body: Center(child: Text('Error: $error')),
      ),
      _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
    };
  }
}

void showSignInError(BuildContext context, Object e) =>
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Sign-in failed: $e')));
