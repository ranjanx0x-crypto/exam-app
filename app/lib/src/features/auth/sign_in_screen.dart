import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../bootstrap/backend_status.dart';
import '../../core/router/app_router.dart';
import '../../l10n/app_localizations.dart';
import 'data/auth_repository.dart';
import 'sign_in_controller.dart';

class SignInScreen extends ConsumerWidget {
  const SignInScreen({super.key});

  static String failureText(AppLocalizations l10n, AuthFailure f) =>
      switch (f.reason) {
        AuthFailureReason.backendUnavailable => l10n.signInBackendUnavailable,
        AuthFailureReason.googleNotConfigured => l10n.signInGoogleNotConfigured,
        AuthFailureReason.network => l10n.signInNetworkError,
        AuthFailureReason.cancelled ||
        AuthFailureReason.unknown => l10n.signInFailed,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(signInControllerProvider);
    final failure = state.failure;

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.appTitle,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(l10n.signInSubtitle, textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  if (ref.watch(backendStatusProvider) is! BackendReady) ...[
                    MaterialBanner(
                      key: const Key('signIn.offlineBanner'),
                      content: Text(l10n.offlineBanner),
                      leading: const Icon(Icons.cloud_off_outlined),
                      actions: [
                        TextButton(
                          onPressed: () => context.push(AppRoutes.backend),
                          child: Text(l10n.settingsBackend),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    key: const Key('signIn.google'),
                    onPressed: state.busy
                        ? null
                        : () => ref
                              .read(signInControllerProvider.notifier)
                              .signInWithGoogle(
                                languageCode: Localizations.localeOf(context)
                                    .languageCode,
                              ),
                    icon: state.busy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.login),
                    label: Text(l10n.signInWithGoogle),
                  ),
                  if (failure != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      failureText(l10n, failure),
                      key: const Key('signIn.error'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                    if (failure.detail != null)
                      SelectableText(
                        failure.detail!,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
