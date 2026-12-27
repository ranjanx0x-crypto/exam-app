import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../l10n/app_localizations.dart';
import '../content/content_providers.dart';
import '../pdf/pdf_screen.dart';

/// Previous papers: official papers/answer keys opened in the app, and
/// five fixed practice tests in the exam's pattern, clearly labelled as new
/// questions.
class PyqScreen extends ConsumerWidget {
  const PyqScreen({super.key, required this.examId});
  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final pyq = ref.watch(pyqProvider(examId));
    final hasPattern = ref.watch(guideProvider(examId)).value?.mock != null;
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
      else if (papers.isEmpty)
        Text(l10n.pyqNone, key: const Key('pyq.none'))
      else
        for (final p in papers)
          Card(
            key: Key('pyq.paper.${p.year}.${papers.indexOf(p)}'),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  if (p.status != PyqStatus.official)
                    Text(
                      p.status == PyqStatus.notPublished
                          ? l10n.pyqNotPublished
                          : l10n.pyqNotFound,
                      style: text.bodySmall,
                    ),
                  if (p.note != null) Text(p.note!, style: text.bodySmall),
                  if (p.testSetId != null)
                    Text(l10n.pyqTestNote, style: text.bodySmall),
                  Wrap(
                    spacing: 8,
                    children: [
                      if (p.testSetId case final id?)
                        FilledButton.icon(
                          key: Key('pyq.test.$id'),
                          onPressed: () => context.push(AppRoutes.quiz(id)),
                          icon: const Icon(Icons.play_arrow_rounded, size: 20),
                          label: Text(l10n.pyqTakeTest),
                        ),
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
    final pattern = <Widget>[
      Text(
        l10n.pyqPatternHeader,
        style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 4),
      Text(l10n.pyqPatternNote, style: text.bodySmall),
      const SizedBox(height: 8),
      if (!hasPattern)
        Text(l10n.pyqNoPattern, key: const Key('pyq.noPattern'))
      else
        for (var n = 1; n <= patternTestCount; n++)
          Card(
            child: ListTile(
              key: Key('pyq.pattern.$n'),
              leading: CircleAvatar(child: Text('$n')),
              title: Text(l10n.pyqPatternTest(n)),
              subtitle: Text(l10n.pyqPatternLabel),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(AppRoutes.mock(examId, pattern: n)),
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
            ...pattern,
          ] else ...[
            ...pattern,
            gap,
            ...official,
          ],
        ],
      ),
    );
  }
}
