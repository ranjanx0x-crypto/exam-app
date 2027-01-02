import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../content/content_providers.dart';

/// Everything about one exam before studying: eligibility, selection
/// stages, paper pattern, full syllabus and where questions come from.
class ExamGuideScreen extends ConsumerWidget {
  const ExamGuideScreen({super.key, required this.examId});
  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final exam = ref.watch(examProvider(examId));
    final guide = ref.watch(guideProvider(examId));
    final subjects = ref.watch(subjectsProvider(examId));
    final text = Theme.of(context).textTheme;

    if (exam case AsyncData(value: null)) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.examNotFound)),
      );
    }
    final loading = guide.isLoading || subjects.isLoading || exam.isLoading;
    final error = guide.error ?? subjects.error ?? exam.error;
    final g = guide.value;

    Widget heading(String s) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        s,
        style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(exam.value?.name.resolve(lang) ?? l10n.guideTitle),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(child: Text('${l10n.loadFailed}\n$error'))
          : ListView(
              key: const Key('guide.list'),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: [
                if (g == null)
                  Card(
                    key: const Key('guide.missing'),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(l10n.guideMissing),
                    ),
                  )
                else ...[
                  if (g.overview != null) ...[
                    heading(l10n.guideOverview),
                    Text(g.overview!.resolve(lang)),
                  ],
                  if (g.eligibility.isNotEmpty) ...[
                    heading(l10n.guideEligibility),
                    Card(
                      key: const Key('guide.eligibility'),
                      child: Column(
                        children: [
                          for (final f in g.eligibility)
                            ListTile(
                              dense: true,
                              title: Text(
                                f.label.resolve(lang),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              subtitle: Text(f.value.resolve(lang)),
                            ),
                        ],
                      ),
                    ),
                  ],
                  if (g.stages.isNotEmpty) ...[
                    heading(l10n.guideStages),
                    for (final (i, s) in g.stages.indexed)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: Brand.blue,
                          foregroundColor: Colors.white,
                          child: Text('${i + 1}'),
                        ),
                        title: Text(s.label.resolve(lang)),
                        subtitle: Text(s.value.resolve(lang)),
                      ),
                  ],
                  if (g.papers.isNotEmpty) ...[
                    heading(l10n.guidePattern),
                    for (final p in g.papers) _PaperCard(paper: p, lang: lang),
                  ],
                ],
                heading(l10n.guideSyllabus),
                for (final s in subjects.value ?? const <Subject>[])
                  Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: ExpansionTile(
                      key: Key('guide.subject.${s.id}'),
                      title: Text(
                        s.name.resolve(lang),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: g?.focus[s.id] == null
                          ? null
                          : Text(g!.focus[s.id]!.resolve(lang)),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final t in s.topics)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Text('•  ${t.name.resolve(lang)}'),
                          ),
                      ],
                    ),
                  ),
                if (g != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    g.officialSourceFound
                        ? l10n.guideOfficial
                        : l10n.guideUnofficial,
                    style: text.bodySmall,
                  ),
                  if (g.sources.isNotEmpty)
                    Text(
                      '${l10n.guideSources}: ${g.sources.join(', ')}',
                      style: text.bodySmall,
                    ),
                ],
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              if (g?.mock != null) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('guide.mock'),
                    onPressed: () => context.push(AppRoutes.mock(examId)),
                    icon: const Icon(Icons.timer_outlined),
                    label: Text(l10n.mockTitle),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  key: const Key('guide.start'),
                  onPressed: (subjects.value ?? const []).isEmpty
                      ? null
                      : () => context.push(AppRoutes.path(examId)),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(l10n.startPreparation),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaperCard extends StatelessWidget {
  const _PaperCard({required this.paper, required this.lang});
  final ExamPaper paper;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              paper.name.resolve(lang),
              style: text.titleSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            Text(
              l10n.paperSummary(
                paper.questionCount,
                paper.totalMarks,
                paper.durationMinutes,
              ),
            ),
            if (paper.negative != null)
              Text(
                paper.negative!.resolve(lang),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            if (paper.sections.isNotEmpty) ...[
              const Divider(),
              for (final s in paper.sections)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(child: Text(s.name.resolve(lang))),
                      Text('${s.questions} Q · ${s.marks} M'),
                    ],
                  ),
                ),
            ],
            if (paper.note != null) ...[
              const SizedBox(height: 6),
              Text(paper.note!.resolve(lang), style: text.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
