import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand.dart';
import '../../l10n/app_localizations.dart';
import '../content/content_providers.dart';
import '../study/study_providers.dart';
import '../study/topic_screen.dart' show lessonLabel;
import 'home_screen.dart';
import 'tab_header.dart';

/// Icon for a subject, guessed from its English name.
IconData subjectIcon(Subject s) {
  final n = (s.name.values['en'] ?? s.id).toLowerCase();
  bool has(List<String> w) => w.any(n.contains);
  if (has(['math', 'arithmetic', 'quantitative', 'numer'])) {
    return Icons.calculate_rounded;
  }
  if (has(['reason', 'logic', 'aptitude'])) return Icons.psychology_rounded;
  if (has(['history', 'odisha', 'culture'])) return Icons.temple_hindu_rounded;
  if (has(['geograph'])) return Icons.public_rounded;
  if (has(['polity', 'constitution', 'civics'])) return Icons.gavel_rounded;
  if (has(['econom'])) return Icons.trending_up_rounded;
  if (has(['science', 'physics', 'chemistry', 'biology'])) {
    return Icons.science_rounded;
  }
  if (has(['computer', 'it '])) return Icons.computer_rounded;
  if (has(['english', 'odia', 'language', 'hindi', 'grammar'])) {
    return Icons.translate_rounded;
  }
  if (has(['data', 'interpret'])) return Icons.bar_chart_rounded;
  if (has(['knowledge', 'awareness', 'current'])) {
    return Icons.lightbulb_rounded;
  }
  return Icons.menu_book_rounded;
}

/// Learn tab: subjects of the goal exam with progress; topics open notes.
class LearnTab extends ConsumerStatefulWidget {
  const LearnTab({super.key});

  @override
  ConsumerState<LearnTab> createState() => _LearnTabState();
}

class _LearnTabState extends ConsumerState<LearnTab> {
  String? _filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final goal = ref.watch(activeGoalProvider);
    final subjects = goal == null ? null : ref.watch(subjectsProvider(goal));
    final progress = ref.watch(topicProgressProvider).value ?? const {};
    final list = subjects?.value ?? const <Subject>[];
    final shown = list.where((s) => _filter == null || s.id == _filter);

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        TabHeader(
          title: l10n.learnTitle,
          bottom: goal == null ? null : GoalSwitcher(goal, dense: true),
        ),
        if (goal == null)
          const NoGoal()
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('learn.guide'),
                    onPressed: () => context.push(AppRoutes.guide(goal)),
                    icon: const Icon(Icons.map_rounded),
                    label: Text(l10n.guideTitle),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('learn.path'),
                    onPressed: () => context.push(AppRoutes.path(goal)),
                    icon: const Icon(Icons.route_rounded),
                    label: Text(l10n.pathTitle),
                  ),
                ),
              ],
            ),
          ),
          if (list.length > 1)
            SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                children: [
                  for (final s in [null, ...list])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        key: Key('learn.filter.${s?.id ?? 'all'}'),
                        label: Text(s?.name.resolve(lang) ?? l10n.filterAll),
                        selected: _filter == s?.id,
                        showCheckmark: false,
                        selectedColor: Brand.blue,
                        labelStyle: TextStyle(
                          color: _filter == s?.id ? Colors.white : null,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => setState(() => _filter = s?.id),
                      ),
                    ),
                ],
              ),
            ),
          switch (subjects!) {
            AsyncError() => Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.loadFailed),
            ),
            AsyncData() when list.isEmpty => Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.examNoSubjects),
            ),
            AsyncData() => Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
              child: Column(
                children: [
                  for (final (i, s) in shown.indexed)
                    _SubjectCard(
                      examId: goal,
                      subject: s,
                      tint: list.indexOf(s),
                      progress: progress,
                      initiallyExpanded: _filter != null || i == 0,
                    ),
                ],
              ),
            ),
            _ => const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            ),
          },
        ],
      ],
    );
  }
}

class _SubjectCard extends StatelessWidget {
  const _SubjectCard({
    required this.examId,
    required this.subject,
    required this.tint,
    required this.progress,
    required this.initiallyExpanded,
  });

  final String examId;
  final Subject subject;
  final int tint;
  final Map<String, TopicProgress> progress;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    TopicProgress? of(Topic t) => progress[topicKey(examId, subject.id, t.id)];
    final total = subject.topics.length;
    final done = subject.topics.where((t) => of(t)?.completed ?? false).length;
    final pct = total == 0 ? 0 : (done * 100 / total).round();
    final (_, fg) = Brand.tiles[tint % Brand.tiles.length];
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          key: Key('learn.subject.${subject.id}'),
          initiallyExpanded: initiallyExpanded,
          tilePadding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
          leading: TintIcon(subjectIcon(subject), tint: tint, size: 52),
          title: Text(
            subject.name.resolve(lang),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 2),
              Text(l10n.subjectProgress(total, pct)),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: pct / 100,
                  minHeight: 5,
                  color: fg,
                  backgroundColor: fg.withValues(alpha: .12),
                ),
              ),
            ],
          ),
          children: [
            // Full lessons first; the syllabus order is kept within each group.
            for (final t in [
              ...subject.topics.where((t) => t.hasFullLesson),
              ...subject.topics.where((t) => !t.hasFullLesson),
            ])
              ListTile(
                key: Key('learn.topic.${t.id}'),
                contentPadding: const EdgeInsets.fromLTRB(24, 0, 16, 0),
                leading: Icon(
                  (of(t)?.completed ?? false)
                      ? Icons.check_circle_rounded
                      : (of(t)?.notesRead ?? false)
                      ? Icons.auto_stories_rounded
                      : Icons.circle_outlined,
                  color: (of(t)?.completed ?? false)
                      ? const Color(0xFF1B8A5A)
                      : fg,
                ),
                title: Text(t.name.resolve(lang)),
                subtitle: Text(
                  lessonLabel(l10n, t),
                  style: t.hasFullLesson
                      ? const TextStyle(
                          color: Color(0xFF1B8A5A),
                          fontWeight: FontWeight.w700,
                        )
                      : null,
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () =>
                    context.push(AppRoutes.topic(examId, subject.id, t.id)),
              ),
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}
