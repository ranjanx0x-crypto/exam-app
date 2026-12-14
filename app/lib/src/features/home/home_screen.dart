import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../content/content_providers.dart';
import '../content/domain/models.dart';

/// Student dashboard: progress summary, exams, recent practice.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final name = ref.watch(authStateProvider).value?.displayName ?? '';
    final exams = ref.watch(examsProvider);
    final attempts = ref.watch(recentAttemptsProvider);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            key: const Key('home.settings'),
            tooltip: l10n.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push(AppRoutes.settings),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(examsProvider),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              name.isEmpty ? l10n.homeWelcome : l10n.homeWelcomeName(name),
              key: const Key('home.welcome'),
              style: text.headlineSmall,
            ),
            const SizedBox(height: 16),
            if (attempts.value case final list? when list.isNotEmpty)
              _StatsCard(attempts: list),
            const SizedBox(height: 16),
            Text(l10n.homeExams, style: text.titleMedium),
            const SizedBox(height: 8),
            switch (exams) {
              AsyncData(:final value) when value.isEmpty => Text(
                l10n.homeNoExamsYet,
                key: const Key('home.noExams'),
              ),
              AsyncData(:final value) => Column(
                children: [
                  for (final e in value)
                    Card(
                      child: ListTile(
                        key: Key('home.exam.${e.id}'),
                        title: Text(e.name.resolve(lang)),
                        subtitle: e.description.resolve(lang).isEmpty
                            ? null
                            : Text(
                                e.description.resolve(lang),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => context.push(AppRoutes.exam(e.id)),
                      ),
                    ),
                ],
              ),
              AsyncError(:final error) => _ErrorText(l10n.loadFailed, error),
              _ => const Center(child: CircularProgressIndicator()),
            },
            const SizedBox(height: 24),
            Text(l10n.homeRecent, style: text.titleMedium),
            const SizedBox(height: 8),
            switch (attempts) {
              AsyncData(:final value) when value.isEmpty => Text(
                l10n.homeNoAttempts,
              ),
              AsyncData(:final value) => Column(
                children: [
                  for (final a in value.take(10)) _AttemptTile(attempt: a),
                ],
              ),
              AsyncError(:final error) => _ErrorText(l10n.loadFailed, error),
              _ => const SizedBox.shrink(),
            },
          ],
        ),
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.attempts});
  final List<Attempt> attempts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = attempts.fold(0, (s, a) => s + a.total);
    final correct = attempts.fold(0, (s, a) => s + a.correct);
    final pct = total == 0 ? 0 : (correct * 100 / total).round();
    final text = Theme.of(context).textTheme;
    Widget stat(String value, String label) => Expanded(
      child: Column(
        children: [
          Text(value, style: text.headlineSmall),
          Text(label, style: text.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
    return Card(
      key: const Key('home.stats'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            stat('${attempts.length}', l10n.statQuizzes),
            stat('$total', l10n.statQuestions),
            stat('$pct%', l10n.statAccuracy),
          ],
        ),
      ),
    );
  }
}

class _AttemptTile extends StatelessWidget {
  const _AttemptTile({required this.attempt});
  final Attempt attempt;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final when = attempt.finishedAt ?? attempt.startedAt;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(child: Text('${(attempt.accuracy * 100).round()}')),
      title: Text(attempt.title),
      subtitle: Text(
        '${l10n.scoreOf(attempt.correct, attempt.total)} · '
        '${DateFormat.yMMMd(Localizations.localeOf(context).toString()).add_jm().format(when)}',
      ),
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message, this.error);
  final String message;
  final Object error;

  @override
  Widget build(BuildContext context) => Text(
    '$message\n$error',
    style: TextStyle(color: Theme.of(context).colorScheme.error),
  );
}
