import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../l10n/app_localizations.dart';
import '../content/content_providers.dart';
import '../home/home_screen.dart' show WeakTile;
import 'data/mock_repository.dart';
import 'mock_providers.dart';
import 'mock_screen.dart' show fmtMarks;

/// What the student should work on: section scores and weak topics from the
/// latest full tests, plus past tests. With [testId], one past test.
class AnalysisScreen extends ConsumerWidget {
  const AnalysisScreen({super.key, required this.examId, this.testId});
  final String examId;
  final String? testId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final history = ref.watch(mockHistoryProvider(examId));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.analysisTitle)),
      body: switch (history) {
        AsyncValue(:final value?) => _body(context, ref, value),
        AsyncError() => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.analysisLoadFailed),
              TextButton(
                onPressed: () => ref.invalidate(recentMocksProvider),
                child: Text(l10n.retry),
              ),
            ],
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _body(
    BuildContext context,
    WidgetRef ref,
    List<MockHistoryEntry> tests,
  ) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final topics = ref.watch(
      testTopicsProvider((examId: examId, oldTests: true)),
    );
    final id = testId;
    if (id != null) {
      final t = tests.where((e) => e.id == id).firstOrNull;
      if (t == null) {
        return _Empty(examId: examId, message: l10n.analysisTestGone);
      }
      final subjects = ref.watch(subjectsProvider(examId)).value ?? const [];
      return ListView(
        key: const Key('analysis.test'),
        padding: const EdgeInsets.all(16),
        children: [
          Text(t.title, style: text.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            l10n.mockScore(fmtMarks(t.score), fmtMarks(t.maxScore)),
            key: const Key('analysis.score'),
            style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
            textAlign: TextAlign.center,
          ),
          Text(
            l10n.resultBreakdown(t.correct, t.wrong, t.skipped),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ..._sections(context, ref, [t]),
          ..._weak(
            context,
            weakSyllabusTopics(examId, subjects, topics[t.id] ?? const {}),
          ),
        ],
      );
    }

    final weak = ref.watch(
      weakTopicsProvider((examId: examId, oldTests: true)),
    );
    if (tests.isEmpty && weak.isEmpty) {
      return _Empty(examId: examId, message: l10n.analysisEmpty);
    }
    final latest = tests.take(analysedTests).toList();
    return ListView(
      key: const Key('analysis.list'),
      padding: const EdgeInsets.all(16),
      children: [
        if (latest.isEmpty) ...[
          _TakeTest(examId: examId),
          const SizedBox(height: 20),
        ] else ...[
          Text(l10n.analysisLastTests(latest.length), style: text.bodyMedium),
          const SizedBox(height: 12),
          ..._sections(context, ref, latest),
        ],
        ..._weak(context, weak),
        if (tests.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text(l10n.mockHistory, style: text.titleMedium),
          for (final t in tests)
            ListTile(
              key: Key('analysis.past.${t.id}'),
              contentPadding: EdgeInsets.zero,
              title: Text(t.title),
              subtitle: Text(
                l10n.resultBreakdown(t.correct, t.wrong, t.skipped),
              ),
              trailing: Text(
                l10n.mockScore(fmtMarks(t.score), fmtMarks(t.maxScore)),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              onTap: () =>
                  context.push(AppRoutes.analysis(examId, testId: t.id)),
            ),
        ],
      ],
    );
  }

  List<Widget> _sections(
    BuildContext context,
    WidgetRef ref,
    List<MockHistoryEntry> tests,
  ) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final scheme = Theme.of(context).colorScheme;
    // Saved names are English; the exam guide has them in the app language.
    final names = {
      for (final s
          in ref.watch(guideProvider(examId)).value?.mock?.sections ??
              const <MockSectionSpec>[])
        s.name.resolve('en'): s.name.resolve(lang),
    };
    final sections = sumTallies([
      for (final t in tests)
        for (final s in t.sections) {s.name: s.tally},
    ]);
    if (sections.isEmpty) return const [];
    return [
      Text(l10n.mockAnalysis, style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 4),
      for (final MapEntry(key: name, value: t) in sections.entries)
        Card(
          key: Key('analysis.section.$name'),
          child: ListTile(
            title: Text(names[name] ?? name),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.resultBreakdown(t.correct, t.wrong, t.skipped)),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: t.pct / 100,
                  color: t.weak ? scheme.error : null,
                ),
              ],
            ),
            trailing: Text(
              t.attempted == 0 ? '–' : l10n.scorePct(t.pct),
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: t.weak ? scheme.error : null,
              ),
            ),
          ),
        ),
      const SizedBox(height: 20),
    ];
  }

  List<Widget> _weak(BuildContext context, List<WeakTopic> weak) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return [
      Text(l10n.analysisTopics, style: text.titleMedium),
      const SizedBox(height: 4),
      if (weak.isEmpty)
        Text(l10n.analysisNoWeak, key: const Key('analysis.noWeak'))
      else ...[
        Text(l10n.analysisHint, style: text.bodySmall),
        const SizedBox(height: 8),
        for (final w in weak.take(15)) WeakTile(topic: w.topic, tally: w.tally),
      ],
    ];
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.examId, required this.message});
  final String examId;
  final String message;

  @override
  Widget build(BuildContext context) => Center(
    key: const Key('analysis.empty'),
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.insights_rounded, size: 64),
          const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          _TakeTest(examId: examId),
        ],
      ),
    ),
  );
}

class _TakeTest extends StatelessWidget {
  const _TakeTest({required this.examId});
  final String examId;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    key: const Key('analysis.takeTest'),
    onPressed: () => context.push(AppRoutes.mock(examId)),
    icon: const Icon(Icons.timer_outlined),
    label: Text(AppLocalizations.of(context).analysisTakeTest),
  );
}
