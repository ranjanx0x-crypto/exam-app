import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bootstrap/backend_status.dart';
import '../../l10n/app_localizations.dart';

class BackendStatusScreen extends ConsumerWidget {
  const BackendStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = ref.watch(backendStatusProvider);

    final children = switch (status) {
      BackendReady(:final projectId) => [
        const Icon(Icons.cloud_done_outlined, size: 48),
        Text(l10n.backendReady(projectId)),
      ],
      BackendNotConfigured(:final missingKeys) => [
        const Icon(Icons.cloud_off_outlined, size: 48),
        Text(l10n.backendNotConfigured),
        const SizedBox(height: 12),
        Text(l10n.backendMissingKeys),
        for (final k in missingKeys) SelectableText('- $k'),
      ],
      BackendFailed(:final error) => [
        const Icon(Icons.error_outline, size: 48),
        Text(l10n.backendFailed),
        SelectableText(l10n.backendErrorDetail(error)),
      ],
    };

    return Scaffold(
      appBar: AppBar(title: Text(l10n.backendTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final c in children)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: c),
        ],
      ),
    );
  }
}
