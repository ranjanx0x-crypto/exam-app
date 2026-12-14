import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand.dart';
import '../../l10n/app_localizations.dart';
import 'tab_header.dart';

/// Exam notifications. Data arrives with the official-source updates
/// pipeline (spec v2 §7); until then this says so plainly.
class UpdatesTab extends StatefulWidget {
  const UpdatesTab({super.key});

  @override
  State<UpdatesTab> createState() => _UpdatesTabState();
}

class _UpdatesTabState extends State<UpdatesTab> {
  String _filter = 'all';

  static const _boards = ['OSSC', 'OSSSC', 'OPSC', 'Odisha Police', 'SSC'];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        TabHeader(
          title: l10n.updatesTitle,
          trailing: const Icon(Icons.notifications_none_rounded),
        ),
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            children: [
              for (final b in ['all', ..._boards])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(b == 'all' ? l10n.filterAll : b),
                    selected: _filter == b,
                    showCheckmark: false,
                    selectedColor: Brand.blue,
                    labelStyle: TextStyle(
                      color: _filter == b ? Colors.white : null,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _filter = b),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          child: Column(
            key: const Key('updates.soon'),
            children: [
              const TintIcon(Icons.campaign_rounded, tint: 1, size: 88),
              const SizedBox(height: 20),
              Text(
                l10n.updatesSoonTitle,
                textAlign: TextAlign.center,
                style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.updatesSoonBody,
                textAlign: TextAlign.center,
                style: text.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
