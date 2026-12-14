import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../l10n/app_localizations.dart';
import 'content_providers.dart';

import 'package:exam_core/exam_core.dart';

/// Subjects -> topics -> practice sets for one exam.
class ExamScreen extends ConsumerWidget {
  const ExamScreen({super.key, required this.examId});

  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = Localizations.localeOf(context).languageCode;
    final exam = ref.watch(examProvider(examId));
    return Scaffold(
      appBar: AppBar(title: Text(exam.value?.name.resolve(lang) ?? '')),
      body: ExamBody(examId: examId),
    );
  }
}

/// Practice sets of one exam, by subject and topic (also the Tests tab).
class ExamBody extends ConsumerWidget {
  const ExamBody({super.key, required this.examId});

  final String examId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final exam = ref.watch(examProvider(examId));
    final subjects = ref.watch(subjectsProvider(examId));
    return switch ((exam, subjects)) {
      (AsyncData(value: null), _) => Center(child: Text(l10n.examNotFound)),
      (AsyncError(:final error), _) || (_, AsyncError(:final error)) => Center(
        child: Text('${l10n.loadFailed}\n$error'),
      ),
      (AsyncData(), AsyncData(value: final list)) when list.isEmpty => Center(
        child: Text(l10n.examNoSubjects),
      ),
      (AsyncData(), AsyncData(value: final list)) => ListView(
        children: [for (final s in list) _SubjectTile(subject: s, lang: lang)],
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };
  }
}

class _SubjectTile extends StatelessWidget {
  const _SubjectTile({required this.subject, required this.lang});
  final Subject subject;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ExpansionTile(
      key: Key('exam.subject.${subject.id}'),
      title: Text(subject.name.resolve(lang)),
      children: [
        for (final t in subject.topics)
          ExpansionTile(
            key: Key('exam.topic.${t.id}'),
            tilePadding: const EdgeInsets.only(left: 32, right: 16),
            title: Text(t.name.resolve(lang)),
            children: t.sets.isEmpty
                ? [ListTile(title: Text(l10n.topicNoSets))]
                : [
                    for (final s in t.sets)
                      ListTile(
                        key: Key('exam.set.${s.id}'),
                        contentPadding: const EdgeInsets.only(
                          left: 48,
                          right: 16,
                        ),
                        title: Text(s.title.resolve(lang)),
                        subtitle: Text(
                          s.premium
                              ? '${l10n.questionCount(s.questionCount)} · ${l10n.premiumLocked}'
                              : l10n.questionCount(s.questionCount),
                        ),
                        leading: Icon(
                          s.premium ? Icons.lock_outline : Icons.quiz_outlined,
                        ),
                        // Premium sets open once subscriptions exist (M12).
                        enabled: !s.premium,
                        onTap: s.premium
                            ? null
                            : () => context.push(AppRoutes.quiz(s.id)),
                      ),
                  ],
          ),
      ],
    );
  }
}
