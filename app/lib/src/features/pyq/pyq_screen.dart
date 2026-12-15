import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/router/app_router.dart';
import '../../l10n/app_localizations.dart';
import '../content/content_providers.dart';

/// Previous papers: links to official papers/answer keys (never copies), and
/// five fixed practice tests in the exam's pattern, clearly labelled as new
/// questions.
class PyqScreen extends ConsumerWidget {
  const PyqScreen({super.key, required this.examId});
  final String examId;

  Future<void> _open(BuildContext context, String url) async {
    final msg = AppLocalizations.of(context).pyqOpenFailed;
    final messenger = ScaffoldMessenger.of(context);
    var ok = false;
    try {
      ok = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {}
    if (!ok) messenger.showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final pyq = ref.watch(pyqProvider(examId));
    final hasPattern = ref.watch(guideProvider(examId)).value?.mock != null;
    final papers = pyq.value?.papers ?? const <PyqPaper>[];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pyqTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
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
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final (label, url) in [
                            (l10n.pyqPaper, p.paperUrl),
                            (l10n.pyqKey, p.keyUrl),
                            (l10n.pyqSource, p.sourceUrl),
                          ])
                            if (url != null)
                              TextButton.icon(
                                onPressed: () => _open(context, url),
                                icon: const Icon(Icons.open_in_new, size: 16),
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
          const SizedBox(height: 20),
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
        ],
      ),
    );
  }
}
