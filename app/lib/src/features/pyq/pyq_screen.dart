import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../l10n/app_localizations.dart';
import '../content/content_providers.dart';
import '../pdf/pdf_screen.dart';
import '../premium/ads.dart';

/// Previous papers: real papers and answer keys opened in the app or taken as
/// a test, full practice papers written by Chakiri Sathi, and five fixed practice tests in the exam's pattern, clearly labelled as new
/// questions.
class PyqScreen extends ConsumerWidget {
  const PyqScreen({super.key, required this.examId});
  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = Localizations.localeOf(context).languageCode;
    final pyq = ref.watch(pyqProvider(examId));
    final guide = ref.watch(guideProvider(examId));
    final hasPattern = guide.value?.mock != null;
    // Only papers that can be opened or taken here: nothing sends the student
    // to a website.
    final papers = [
      for (final p in pyq.value?.papers ?? const <PyqPaper>[])
        if (p.paperUrl != null || p.keyUrl != null || p.testSetId != null) p,
    ];
    const gap = SizedBox(height: 20);
    final official = <Widget>[
      Text(
        l10n.pyqOfficialHeader,
        style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 4),
      Text(l10n.pyqOfficialNote, style: text.bodySmall),
      const SizedBox(height: 8),
      if (pyq.isLoading)
        const Center(child: CircularProgressIndicator())
      else if (pyq.hasError)
        _LoadFailed(
          key: const Key('pyq.failed'),
          message: l10n.pyqLoadFailed,
          onRetry: () => ref.invalidate(pyqProvider(examId)),
        )
      else if (papers.isEmpty)
        Text(l10n.pyqNone, key: const Key('pyq.none'))
      else
        for (final p in papers)
          Card(
            key: Key('pyq.paper.${p.year}.${papers.indexOf(p)}'),
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(switch (p.status) {
                    PyqStatus.official => l10n.pyqOfficial,
                    PyqStatus.copy => l10n.pyqCopy,
                    PyqStatus.notPublished => l10n.pyqNotPublished,
                    PyqStatus.notFound => l10n.pyqNotFound,
                  }, style: text.bodySmall),
                  if (p.note != null) Text(p.note!, style: text.bodySmall),
                  if (p.testSetId case final id?) ...[
                    const SizedBox(height: 10),
                    _TakeTest(
                      key: Key('pyq.test.$id'),
                      label: p.testQuestions > 0
                          ? '${l10n.pyqTakeTest} · '
                                '${l10n.questionCount(p.testQuestions)}'
                          : l10n.pyqTakeTest,
                      onPressed: () => context.push(AppRoutes.quiz(id)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.boardAnswers ? l10n.pyqTestNoteBoard : l10n.pyqTestNote,
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 4),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final (label, url) in [
                        (l10n.pyqPaper, p.paperUrl),
                        (l10n.pyqKey, p.keyUrl),
                      ])
                        if (url != null)
                          OutlinedButton.icon(
                            onPressed: () => openPdf(
                              context,
                              url: url,
                              title: '${p.title} · $label',
                            ),
                            icon: const Icon(
                              Icons.picture_as_pdf_rounded,
                              size: 18,
                            ),
                            label: Text(label),
                          ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      if (pyq.value?.checkedOn case final d?)
        Text(l10n.pyqChecked(d), style: text.bodySmall),
    ];
    final practice = <Widget>[
      if (pyq.value?.practice case final list? when list.isNotEmpty) ...[
        Text(
          l10n.practicePaperHeader,
          style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 4),
        Text(l10n.practicePaperNote, style: text.bodySmall),
        const SizedBox(height: 8),
        for (final p in list)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.title.resolve(lang),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${l10n.pyqPatternLabel} · '
                    '${l10n.questionCount(p.questions)}',
                    style: text.bodySmall,
                  ),
                  if (p.sections.isNotEmpty)
                    Text(
                      [
                        for (final (name, n) in p.sections)
                          '${name.resolve(lang)} $n',
                      ].join(' · '),
                      style: text.bodySmall,
                    ),
                  // Both languages, the app's own language first.
                  for (final l in [
                    lang,
                    ...p.sets.keys.where((l) => l != lang),
                  ])
                    if (p.sets[l] case final id?) ...[
                      const SizedBox(height: 10),
                      _TakeTest(
                        key: Key('pyq.practice.$id'),
                        label:
                            '${l10n.pyqTakeTest} · '
                            '${l == 'or' ? 'ଓଡ଼ିଆ' : 'English'}',
                        onPressed: () => context.push(AppRoutes.quiz(id)),
                      ),
                    ],
                ],
              ),
            ),
          ),
        gap,
      ],
    ];
    final pattern = <Widget>[
      Text(
        l10n.pyqPatternHeader,
        style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 4),
      Text(l10n.pyqPatternNote, style: text.bodySmall),
      const SizedBox(height: 8),
      if (guide.isLoading)
        const Center(child: CircularProgressIndicator())
      else if (guide.hasError)
        _LoadFailed(
          key: const Key('pyq.patternFailed'),
          message: l10n.pyqPatternLoadFailed,
          onRetry: () => ref.invalidate(guideProvider(examId)),
        )
      else if (!hasPattern)
        Text(l10n.pyqNoPattern, key: const Key('pyq.noPattern'))
      else
        for (var n = 1; n <= patternTestCount; n++)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(child: Text('$n')),
                    title: Text(l10n.pyqPatternTest(n)),
                    subtitle: Text(l10n.pyqPatternLabel),
                  ),
                  _TakeTest(
                    key: Key('pyq.pattern.$n'),
                    label: l10n.pyqTakeTest,
                    onPressed: () =>
                        context.push(AppRoutes.mock(examId, pattern: n)),
                  ),
                ],
              ),
            ),
          ),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pyqTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (papers.isNotEmpty) ...[
            ...official,
            gap,
            ...practice,
            ...pattern,
          ] else ...[
            ...practice,
            ...pattern,
            gap,
            ...official,
          ],
          const Center(child: AdBanner()),
        ],
      ),
    );
  }
}

class _TakeTest extends StatelessWidget {
  const _TakeTest({super.key, required this.label, required this.onPressed});
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
    onPressed: onPressed,
    icon: const Icon(Icons.play_arrow_rounded),
    label: Text(label),
  );
}

/// Loading failed (often: no internet). Never shown as "no papers".
class _LoadFailed extends StatelessWidget {
  const _LoadFailed({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(message, textAlign: TextAlign.center),
      TextButton(
        onPressed: onRetry,
        child: Text(AppLocalizations.of(context).retry),
      ),
    ],
  );
}
