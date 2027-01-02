import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../l10n/app_localizations.dart';
import '../premium/billing.dart';

/// One question set with a visible "Start full test" button.
class SetCard extends ConsumerWidget {
  const SetCard({
    super.key,
    required this.set,
    this.keyPrefix = 'exam.set',
    this.extra = false,
  });
  final SetSummary set;
  final String keyPrefix;

  /// Second and later tests of a topic: part of Premium once it is on sale.
  final bool extra;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final locked = extra && !ref.watch(premiumUnlockedProvider);
    void start() => context.push(AppRoutes.quiz(set.id));
    return Card(
      margin: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              key: Key('$keyPrefix.${set.id}'),
              leading: Icon(
                set.premium || locked
                    ? Icons.lock_outline
                    : Icons.quiz_outlined,
              ),
              title: Text(set.title.resolve(lang)),
              subtitle: Text(
                set.premium
                    ? '${l10n.questionCount(set.questionCount)} · ${l10n.premiumLocked}'
                    : l10n.questionCount(set.questionCount),
              ),
              // Premium sets open once subscriptions exist (M12).
              enabled: !set.premium,
              onTap: set.premium
                  ? null
                  : locked
                  ? () => context.push(AppRoutes.premium)
                  : start,
            ),
            if (locked && !set.premium)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: OutlinedButton.icon(
                  key: Key('$keyPrefix.locked.${set.id}'),
                  onPressed: () => context.push(AppRoutes.premium),
                  icon: const Icon(Icons.workspace_premium_rounded),
                  label: Text(l10n.premiumUnlock),
                ),
              )
            else if (!set.premium)
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: FilledButton.icon(
                  onPressed: start,
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(l10n.startFullTest),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
