import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../study/study_providers.dart';
import 'content_providers.dart';
import 'data/content_repository.dart';

import 'package:exam_core/exam_core.dart';

/// Loads a question set and runs a practice quiz.
class QuizScreen extends ConsumerWidget {
  const QuizScreen({super.key, required this.setId});

  final String setId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return switch (ref.watch(questionSetProvider(setId))) {
      AsyncData(:final value) => _QuizRunner(set: value),
      AsyncError(:final error) => Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              switch (error) {
                ContentAccessDenied() => l10n.premiumLocked,
                ContentNotFound() => l10n.setNotFound,
                FormatException(:final message) =>
                  '${l10n.setContentError}\n$message',
                _ => '${l10n.loadFailed}\n$error',
              },
              key: const Key('quiz.error'),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
      _ => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
    };
  }
}

class _QuizRunner extends ConsumerStatefulWidget {
  const _QuizRunner({required this.set});
  final QuestionSet set;

  @override
  ConsumerState<_QuizRunner> createState() => _QuizRunnerState();
}

enum _SaveState { idle, saving, saved, failed }

class _QuizRunnerState extends ConsumerState<_QuizRunner> {
  late final QuizSession _session = QuizSession(widget.set);
  Attempt? _result;
  _SaveState _save = _SaveState.idle;

  /// Optional exam-pace timer: one minute per question, auto-finishes.
  Timer? _timer;
  int? _left;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    if (_timer != null) {
      _timer!.cancel();
      setState(() {
        _timer = null;
        _left = null;
      });
      return;
    }
    setState(() => _left = widget.set.questions.length * 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _result != null) return;
      setState(() => _left = _left! - 1);
      if (_left! <= 0) {
        final l10n = AppLocalizations.of(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.mockTimeUp)));
        _finish();
      }
    });
  }

  Future<void> _finish() async {
    _timer?.cancel();
    final lang = Localizations.localeOf(context).languageCode;
    setState(() => _result = _session.finish(languageCode: lang));
    await _persist();
  }

  Future<void> _persist() async {
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null || _result == null) return;
    setState(() => _save = _SaveState.saving);
    try {
      // Plan progress first: it is idempotent, so a retry after a failed
      // attempt write is safe.
      final a = _result!;
      final profile = ref.read(userProfileProvider).value;
      if (profile != null && a.total > 0) {
        await ref
            .read(studyRepositoryProvider)
            .recordTest(
              uid,
              examId: a.examId,
              subjectId: a.subjectId,
              topicId: a.topicId,
              pct: (a.correct * 100 / a.total).round(),
              previous: ref
                  .read(topicProgressProvider)
                  .value?[topicKey(a.examId, a.subjectId, a.topicId)],
              profile: profile,
              today: dayString(ref.read(clockProvider)()),
            );
      }
      await ref.read(attemptRepositoryProvider).save(uid, a);
      if (mounted) setState(() => _save = _SaveState.saved);
    } catch (_) {
      if (mounted) setState(() => _save = _SaveState.failed);
    }
  }

  Future<bool> _confirmLeave() async {
    final l10n = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(l10n.quizLeaveTitle),
            content: Text(l10n.quizLeaveBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                key: const Key('quiz.leaveConfirm'),
                onPressed: () => Navigator.pop(c, true),
                child: Text(l10n.quizLeave),
              ),
            ],
          ),
        ) ??
        false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final result = _result;
    final title = widget.set.title.resolve(lang);

    return PopScope(
      canPop: result != null || _session.answeredCount == 0,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _confirmLeave()) nav.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          actions: [
            if (result == null && _left != null)
              Center(
                child: Text(
                  '${(_left! ~/ 60).toString().padLeft(2, '0')}:'
                  '${(_left! % 60).toString().padLeft(2, '0')}',
                  key: const Key('quiz.timer'),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            if (result == null)
              IconButton(
                key: const Key('quiz.timerToggle'),
                tooltip: l10n.practiceTimer,
                icon: Icon(
                  _left == null
                      ? Icons.timer_outlined
                      : Icons.timer_off_outlined,
                ),
                onPressed: _toggleTimer,
              ),
          ],
        ),
        body: result == null ? _question(l10n) : _results(l10n, result),
      ),
    );
  }

  Widget _question(AppLocalizations l10n) {
    final i = _session.index;
    final q = _session.current;
    final chosen = _session.answerAt(i);
    final answered = chosen >= 0;
    final scheme = Theme.of(context).colorScheme;

    Color? tint(int o) {
      if (!answered) return null;
      if (o == q.correctIndex) return Colors.green.withValues(alpha: 0.18);
      if (o == chosen) return scheme.errorContainer;
      return null;
    }

    return Column(
      children: [
        LinearProgressIndicator(value: (i + 1) / _session.length),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.questionOf(i + 1, _session.length),
                key: const Key('quiz.progress'),
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Text(q.text, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 16),
              for (var o = 0; o < q.options.length; o++)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: tint(o),
                  child: ListTile(
                    key: Key('quiz.option.$o'),
                    leading: CircleAvatar(
                      radius: 14,
                      child: Text(String.fromCharCode(65 + o)),
                    ),
                    title: Text(q.options[o]),
                    trailing: !answered
                        ? null
                        : o == q.correctIndex
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : o == chosen
                        ? Icon(Icons.cancel, color: scheme.error)
                        : null,
                    onTap: answered
                        ? null
                        : () => setState(() => _session.answer(o)),
                  ),
                ),
              if (answered) ...[
                const SizedBox(height: 12),
                Text(
                  chosen == q.correctIndex ? l10n.correct : l10n.incorrect,
                  key: const Key('quiz.feedback'),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: chosen == q.correctIndex
                        ? Colors.green
                        : scheme.error,
                  ),
                ),
                if (q.explanation.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(q.explanation),
                ],
              ],
            ],
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                OutlinedButton(
                  onPressed: i == 0 ? null : () => setState(_session.previous),
                  child: Text(l10n.previous),
                ),
                const Spacer(),
                if (!_session.isLast)
                  FilledButton(
                    key: const Key('quiz.next'),
                    onPressed: () => setState(_session.next),
                    child: Text(answered ? l10n.next : l10n.skip),
                  )
                else
                  FilledButton(
                    key: const Key('quiz.finish'),
                    onPressed: _finish,
                    child: Text(l10n.finish),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _results(AppLocalizations l10n, Attempt a) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.scoreOf(a.correct, a.total),
          key: const Key('quiz.score'),
          style: text.headlineMedium,
          textAlign: TextAlign.center,
        ),
        Text(
          l10n.resultBreakdown(a.correct, a.wrong, a.skipped),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        switch (_save) {
          _SaveState.saving => Text(l10n.saving, textAlign: TextAlign.center),
          _SaveState.saved => Text(
            l10n.savedToHistory,
            key: const Key('quiz.saved'),
            textAlign: TextAlign.center,
          ),
          _SaveState.failed => Column(
            children: [
              Text(
                l10n.saveFailed,
                key: const Key('quiz.saveFailed'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              TextButton(onPressed: _persist, child: Text(l10n.retry)),
            ],
          ),
          _SaveState.idle => const SizedBox.shrink(),
        },
        const Divider(height: 32),
        Text(l10n.review, style: text.titleMedium),
        for (var i = 0; i < widget.set.questions.length; i++)
          _ReviewTile(
            number: i + 1,
            question: widget.set.questions[i],
            chosen: a.answers[i],
          ),
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('quiz.done'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.done),
        ),
      ],
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({
    required this.number,
    required this.question,
    required this.chosen,
  });

  final int number;
  final Question question;
  final int chosen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ok = chosen == question.correctIndex;
    final icon = chosen < 0
        ? const Icon(Icons.remove_circle_outline)
        : ok
        ? const Icon(Icons.check_circle, color: Colors.green)
        : Icon(Icons.cancel, color: Theme.of(context).colorScheme.error);
    return ExpansionTile(
      leading: icon,
      title: Text('$number. ${question.text}'),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      expandedCrossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${l10n.yourAnswer}: ${chosen < 0 ? l10n.skipped : question.options[chosen]}',
        ),
        Text(
          '${l10n.correctAnswer}: ${question.options[question.correctIndex]}',
        ),
        if (question.explanation.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(question.explanation),
        ],
      ],
    );
  }
}
