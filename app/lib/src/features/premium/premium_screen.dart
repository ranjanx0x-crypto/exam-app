import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'billing.dart';

/// Premium: Rs 49/month or Rs 399/year via Google Play. Prices come from
/// Play; before the product exists everything is free ("test mode").
class PremiumScreen extends ConsumerWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final s = ref.watch(premiumProvider).value ?? const PremiumState();
    final billing = ref.watch(billingServiceProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.premiumTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Icon(
            Icons.workspace_premium_rounded,
            size: 72,
            color: Brand.gold,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.premiumHeadline,
            textAlign: TextAlign.center,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          for (final f in [l10n.premiumF1, l10n.premiumF2, l10n.premiumF3])
            ListTile(
              dense: true,
              leading: Icon(
                Icons.check_circle_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(f),
            ),
          Text(l10n.premiumFree, style: text.bodySmall),
          const SizedBox(height: 16),
          if (s.active)
            Card(
              key: const Key('premium.active'),
              color: Brand.goldSoft,
              child: ListTile(
                textColor: Brand.onGold,
                iconColor: Brand.onGold,
                leading: const Icon(Icons.verified_rounded),
                title: Text(l10n.premiumActive),
              ),
            )
          else if (!s.enforced)
            Card(
              key: const Key('premium.testMode'),
              child: ListTile(
                leading: const Icon(Icons.info_outline_rounded),
                title: Text(l10n.premiumNotYet),
              ),
            )
          else
            for (final p in s.plans)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FilledButton(
                  key: Key('premium.buy.${p.id}'),
                  onPressed: s.pending ? null : () => billing.buy(p.id),
                  child: Text(switch (p.period) {
                    PlanPeriod.monthly => l10n.premiumMonthly(p.price),
                    PlanPeriod.yearly => l10n.premiumYearly(p.price),
                    PlanPeriod.other => '${p.title} · ${p.price}',
                  }),
                ),
              ),
          if (s.pending) Text(l10n.premiumPending, textAlign: TextAlign.center),
          if (s.storeAvailable)
            TextButton(
              key: const Key('premium.restore'),
              onPressed: billing.restore,
              child: Text(l10n.premiumRestore),
            ),
          const SizedBox(height: 8),
          Text(l10n.premiumTerms, style: text.bodySmall),
        ],
      ),
    );
  }
}
