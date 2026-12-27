import 'package:exam_core/exam_core.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../l10n/app_localizations.dart';

/// One question set with a visible "Start full test" button.
class SetCard extends StatelessWidget {
  const SetCard({super.key, required this.set, this.keyPrefix = 'exam.set'});
  final SetSummary set;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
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
                set.premium ? Icons.lock_outline : Icons.quiz_outlined,
              ),
              title: Text(set.title.resolve(lang)),
              subtitle: Text(
                set.premium
                    ? '${l10n.questionCount(set.questionCount)} · ${l10n.premiumLocked}'
                    : l10n.questionCount(set.questionCount),
              ),
              // Premium sets open once subscriptions exist (M12).
              enabled: !set.premium,
              onTap: set.premium ? null : start,
            ),
            if (!set.premium)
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
