import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../l10n/app_localizations.dart';

/// Shown to students under 18. Indian law asks for verified consent of a
/// parent, which the app cannot check yet, so it is for adults only
/// (docs/DECISIONS.md). Settings stay open for sign-out and account deletion.
class AdultsOnlyScreen extends StatelessWidget {
  const AdultsOnlyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adultsOnlyTitle),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(l10n.adultsOnlyBody, key: const Key('adultsOnly.body')),
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const Key('adultsOnly.settings'),
            onPressed: () => context.push(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
            label: Text(l10n.settingsTitle),
          ),
        ],
      ),
    );
  }
}
