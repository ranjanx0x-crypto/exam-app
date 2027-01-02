import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../content/content_providers.dart';
import '../study/study_providers.dart';
import '../study/topic_screen.dart' show lessonLabel;

/// Guided study path: one series per syllabus subject, topics in order;
/// each topic is notes first, then practice from easy to hard.
class PrepPathScreen extends ConsumerWidget {
  const PrepPathScreen({super.key, required this.examId});
  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final exam = ref.watch(examProvider(examId)).value;
    final subjects = ref.watch(subjectsProvider(examId));
    final progress = ref.watch(topicProgressProvider).value ?? const {};
    final hasMock = ref.watch(guideProvider(examId)).value?.mock != null;

    return Scaffold(
      appBar: AppBar(title: Text(exam?.name.resolve(lang) ?? l10n.pathTitle)),
      body: switch (subjects) {
        AsyncError(:final error) => Center(
          child: Text('${l10n.loadFailed}\n$error'),
        ),
        AsyncData(value: final list) => _body(
          context,
          l10n,
          lang,
          [...list]..sort((a, b) => a.order.compareTo(b.order)),
          progress,
          hasMock,
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _body(
    BuildContext context,
    AppLocalizations l10n,
    String lang,
    List<Subject> subjects,
    Map<String, TopicProgress> progress,
    bool hasMock,
  ) {
    final text = Theme.of(context).textTheme;
    final all = [
      for (final s in subjects)
        for (final t in s.topics) (s, t),
    ];
    TopicProgress? p(Subject s, Topic t) =>
        progress[topicKey(examId, s.id, t.id)];
    final done = all.where((e) => p(e.$1, e.$2)?.completed ?? false).length;
    final next = all
        .where((e) => !(p(e.$1, e.$2)?.completed ?? false))
        .firstOrNull;

    return ListView(
      key: const Key('path.list'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Card(
          color: Brand.blue,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.pathTitle,
                  style: text.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.pathProgress(done, all.length),
                  key: const Key('path.progress'),
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: all.isEmpty ? 0 : done / all.length,
                  color: Brand.gold,
                  backgroundColor: Colors.white24,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.pathHow,
                  style: const TextStyle(color: Color(0xFFD5E0F7)),
                ),
              ],
            ),
          ),
        ),
        for (final (si, s) in subjects.indexed) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 18, 4, 6),
            child: Text(
              '${l10n.pathSeries(si + 1)} · ${s.name.resolve(lang)}',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          for (final (ti, t) in s.topics.indexed)
            _TopicStep(
              number: ti + 1,
              subject: s,
              topic: t,
              progress: p(s, t),
              isNext: next != null && next.$1 == s && next.$2 == t,
              examId: examId,
              lang: lang,
            ),
          if (hasMock)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                key: Key('path.mock.${s.id}'),
                onPressed: () => context.push(AppRoutes.mock(examId)),
                icon: const Icon(Icons.timer_outlined),
                label: Text(l10n.mockStart),
              ),
            ),
        ],
      ],
    );
  }
}

class _TopicStep extends StatelessWidget {
  const _TopicStep({
    required this.number,
    required this.subject,
    required this.topic,
    required this.progress,
    required this.isNext,
    required this.examId,
    required this.lang,
  });

  final int number;
  final Subject subject;
  final Topic topic;
  final TopicProgress? progress;
  final bool isNext;
  final String examId;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final completed = progress?.completed ?? false;
    final read = progress?.notesRead ?? false;
    final best = progress?.bestPct;
    Widget chip(IconData icon, String label, bool on) => Padding(
      padding: const EdgeInsets.only(right: 6, top: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            on ? Icons.check_circle_rounded : icon,
            size: 16,
            color: on ? const Color(0xFF0F6B57) : Colors.grey,
          ),
          const SizedBox(width: 3),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: isNext
          ? RoundedRectangleBorder(
              side: const BorderSide(color: Brand.gold, width: 2),
              borderRadius: BorderRadius.circular(12),
            )
          : null,
      child: ListTile(
        key: Key('path.topic.${topic.id}'),
        leading: CircleAvatar(
          backgroundColor: completed ? const Color(0xFFE3F4EF) : Brand.blueSoft,
          foregroundColor: completed ? const Color(0xFF0F6B57) : Brand.blue,
          child: completed ? const Icon(Icons.check_rounded) : Text('$number'),
        ),
        title: Text(topic.name.resolve(lang)),
        subtitle: Wrap(
          children: [
            if (isNext)
              Padding(
                padding: const EdgeInsets.only(right: 6, top: 4),
                child: Text(
                  l10n.pathNext,
                  style: const TextStyle(
                    color: Brand.onGold,
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ),
            chip(Icons.menu_book_outlined, lessonLabel(l10n, topic), read),
            chip(
              Icons.quiz_outlined,
              best == null ? l10n.pathPractice : '${l10n.pathPractice} $best%',
              best != null,
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () =>
            context.push(AppRoutes.topic(examId, subject.id, topic.id)),
      ),
    );
  }
}
