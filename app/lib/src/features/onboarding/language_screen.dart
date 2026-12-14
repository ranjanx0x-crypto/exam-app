import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand.dart';
import '../../l10n/app_localizations.dart';

/// First-launch language picker, shown before sign-in. Odia first.
class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final or = lookupAppLocalizations(const Locale('or'));
    final en = lookupAppLocalizations(const Locale('en'));
    Future<void> pick(String code) => ref
        .read(settingsControllerProvider.notifier)
        .chooseLanguage(Locale(code));

    return Scaffold(
      body: Column(
        children: [
          BrandHeader(
            padding: const EdgeInsets.fromLTRB(24, 48, 24, 40),
            child: Column(
              children: [
                const BrandLogo(size: 34),
                const SizedBox(height: 14),
                Text(
                  en.appTagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, color: Colors.white),
                ),
                const SizedBox(height: 4),
                Text(
                  or.appTagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFFD5E0F7),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
              children: [
                Text(
                  '${or.langPickTitle}\n${en.langPickTitle}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 24),
                _LanguageButton(
                  key: const Key('lang.or'),
                  letter: 'ଅ',
                  name: 'ଓଡ଼ିଆ',
                  hint: 'Odia',
                  highlighted: true,
                  onTap: () => pick('or'),
                ),
                const SizedBox(height: 14),
                _LanguageButton(
                  key: const Key('lang.en'),
                  letter: 'A',
                  name: 'English',
                  hint: 'ଇଂରାଜୀ',
                  onTap: () => pick('en'),
                ),
                const SizedBox(height: 20),
                Text(
                  '${or.langChangeLater}\n${en.langChangeLater}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LanguageButton extends StatelessWidget {
  const _LanguageButton({
    super.key,
    required this.letter,
    required this.name,
    required this.hint,
    required this.onTap,
    this.highlighted = false,
  });

  final String letter;
  final String name;
  final String hint;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final fg = highlighted
        ? Brand.onGold
        : Theme.of(context).colorScheme.primary;
    return Material(
      color: highlighted ? Brand.gold : Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: highlighted
            ? BorderSide.none
            : BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: highlighted ? Colors.white : Brand.blueSoft,
                child: Text(
                  letter,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Brand.blue,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                    Text(hint, style: TextStyle(color: fg)),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: fg, size: 28),
            ],
          ),
        ),
      ),
    );
  }
}
