import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/router/app_router.dart';
import '../../core/settings/settings_controller.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    const locales = AppLocalizations.supportedLocales;
    final user = ref.watch(authStateProvider).value;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        children: [
          if (user != null) ...[
            ListTile(
              key: const Key('settings.account'),
              leading: const Icon(Icons.account_circle_outlined),
              title: Text(user.displayName ?? ''),
              subtitle: Text(user.email ?? ''),
            ),
            ListTile(
              key: const Key('settings.signOut'),
              leading: const Icon(Icons.logout),
              title: Text(l10n.signOut),
              onTap: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: Text(l10n.signOutConfirmTitle),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: Text(l10n.cancel),
                      ),
                      FilledButton(
                        key: const Key('settings.signOutConfirm'),
                        onPressed: () => Navigator.pop(c, true),
                        child: Text(l10n.signOut),
                      ),
                    ],
                  ),
                );
                if (ok == true) {
                  await ref.read(authRepositoryProvider).signOut();
                }
              },
            ),
            const Divider(),
          ],
          ListTile(title: Text(l10n.settingsTheme)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<ThemeMode>(
              key: const Key('settings.theme'),
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: Text(l10n.themeSystem),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(l10n.themeLight),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(l10n.themeDark),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (s) => controller.setThemeMode(s.first),
            ),
          ),
          // Shown only once more than one language is translated.
          if (locales.length > 1) ...[
            ListTile(title: Text(l10n.settingsLanguage)),
            RadioGroup<String>(
              groupValue: settings.locale?.languageCode ?? '',
              onChanged: (code) => controller.setLocale(
                code == null || code.isEmpty ? null : Locale(code),
              ),
              child: Column(
                children: [
                  RadioListTile<String>(
                    value: '',
                    title: Text(l10n.languageSystem),
                  ),
                  for (final l in locales)
                    RadioListTile<String>(
                      value: l.languageCode,
                      key: Key('settings.lang.${l.languageCode}'),
                      title: Text(lookupAppLocalizations(l).languageName),
                    ),
                ],
              ),
            ),
          ],
          const Divider(),
          ListTile(
            key: const Key('settings.backend'),
            leading: const Icon(Icons.cloud_outlined),
            title: Text(l10n.settingsBackend),
            onTap: () => context.push(AppRoutes.backend),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.settingsAbout),
            onTap: () async {
              final info = await PackageInfo.fromPlatform();
              if (!context.mounted) return;
              showAboutDialog(
                context: context,
                applicationName: l10n.appTitle,
                applicationVersion: l10n.aboutVersion(
                  '${info.version}+${info.buildNumber}',
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
