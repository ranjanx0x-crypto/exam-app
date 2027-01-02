import 'dart:async';

import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../content/content_providers.dart';
import 'mock_providers.dart';
import '../premium/billing.dart';
import '../../core/router/app_router.dart';

import 'package:go_router/go_router.dart';

String fmtMarks(double v) =>
    v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);

String _fmtTime(int seconds) {
  final h = seconds ~/ 3600, m = (seconds % 3600) ~/ 60, s = seconds % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
}

/// Full mock test in the real exam's pattern: intro → timed test with
/// palette and mark-for-review → score and section analysis.
class MockScreen extends ConsumerStatefulWidget {
  const MockScreen({super.key, required this.examId, this.pattern});
  final String examId;

  /// Previous-year pattern test number (1..5): a fixed paper. Null = a
  /// fresh mock from unseen questions.
  final int? pattern;

  @override
  ConsumerState<MockScreen> createState() => _MockScreenState();
}

enum _Save { idle, saving, saved, failed }

class _MockScreenState extends ConsumerState<MockScreen> {
  MockPaper? _paper;
  Object? _error;
  bool _building = false;
  MockSession? _session;
  Timer? _timer;
  int _elapsed = 0;
  _Save _save = _Save.idle;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _build(MockBlueprint bp) async {
    if (_building || _paper != null) return;
    _building = true;
    final lang = Localizations.localeOf(context).languageCode;
    final l10n = AppLocalizations.of(context);
    try {
      final uid = ref.read(authStateProvider).value?.uid;
      final bank = await ref
          .read(contentRepositoryProvider)
          .getBank(widget.examId);
      final seen = uid == null
          ? <String>{}
          : await ref.read(mockRepositoryProvider).getSeen(uid, widget.examId);
      final n = widget.pattern;
      final paper = n == null
          ? assembleMock(
              blueprint: bp,
              bank: bankFrom(bank),
              seen: seen,
              language: lang,
            )
          : assemblePatternTest(
              blueprint: bp,
              bank: bankFrom(bank),
              number: n,
              language: lang,
              name: LocalizedText({
                lang:
                    '${l10n.pyqPatternTest(n)} · '
                    '${bp.name.resolve(lang)}',
              }),
            );
      if (mounted) setState(() => _paper = paper);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      _building = false;
    }
  }

  void _start() {
    final s = MockSession(_paper!);
    setState(() {
      _session = s;
      _elapsed = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsed++);
      if (_remaining <= 0) _submit(auto: true);
    });
  }

  /// Seconds left: tick count, but never more than the wall clock allows
  /// (the app may have been in the background).
  int get _remaining {
    final s = _session!;
    final byTicks = s.paper.durationSeconds - _elapsed;
    final byClock = s.remaining(DateTime.now()).inSeconds;
    return byTicks < byClock ? byTicks : byClock;
  }

  Future<void> _submit({bool auto = false}) async {
    final s = _session!;
    if (s.submitted) return;
    _timer?.cancel();
    final l10n = AppLocalizations.of(context);
    setState(
      () => s.submit(
        now: s.startedAt.add(Duration(seconds: _elapsed)),
        auto: auto,
      ),
    );
    if (auto) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.mockTimeUp)));
    }
    await _persist();
  }

  Future<void> _persist() async {
    final s = _session!;
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    final lang = Localizations.localeOf(context).languageCode;
    setState(() => _save = _Save.saving);
    try {
      await ref
          .read(mockRepositoryProvider)
          .save(
            uid,
            examId: widget.examId,
            title: s.paper.blueprint.name.resolve(lang),
            language: lang,
            session: s,
          );
      if (mounted) setState(() => _save = _Save.saved);
    } catch (_) {
      if (mounted) setState(() => _save = _Save.failed);
    }
  }

  Future<void> _confirmSubmit() async {
    final l10n = AppLocalizations.of(context);
    final s = _session!;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l10n.mockSubmitTitle),
        content: Text(
          l10n.mockSubmitBody(s.answeredCount, s.length, s.markedCount),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('mock.submitConfirm'),
            onPressed: () => Navigator.pop(c, true),
            child: Text(l10n.mockSubmit),
          ),
        ],
      ),
    );
    if (ok ?? false) await _submit();
  }

  Future<bool> _confirmLeave() async {
    final l10n = AppLocalizations.of(context);
    return await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(l10n.quizLeaveTitle),
            content: Text(l10n.mockLeaveBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                key: const Key('mock.leaveConfirm'),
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
    final s = _session;
    final running = s != null && !s.submitted;
    return PopScope(
      canPop: !running,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final nav = Navigator.of(context);
        if (await _confirmLeave()) {
          _timer?.cancel();
          nav.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _paper?.blueprint.name.resolve(lang) ?? l10n.mockTitle,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            if (running)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Center(
                  child: Container(
                    key: const Key('mock.timer'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _remaining < 300
                          ? Theme.of(context).colorScheme.errorContainer
                          : Brand.goldSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      _fmtTime(_remaining.clamp(0, 1 << 30)),
                      style: TextStyle(
                        color: _remaining < 300
                            ? Theme.of(context).colorScheme.onErrorContainer
                            : Brand.onGold,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: s == null
            ? _intro(l10n, lang)
            : s.submitted
            ? _results(l10n, lang, s)
            : _question(l10n, lang, s),
      ),
    );
  }

  Widget _intro(AppLocalizations l10n, String lang) {
    final guide = ref.watch(guideProvider(widget.examId));
    final history = ref.watch(mockHistoryProvider(widget.examId)).value;
    final text = Theme.of(context).textTheme;
    if (guide.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final bp = guide.value?.mock;
    if (guide.hasError || _error != null) {
      return Center(
        child: Text('${l10n.loadFailed}\n${guide.error ?? _error}'),
      );
    }
    if (bp == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            l10n.mockUnavailable,
            key: const Key('mock.unavailable'),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    final paper = _paper;
    if (paper == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _build(bp));
      return const Center(child: CircularProgressIndicator());
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          paper.blueprint.name.resolve(lang),
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (widget.pattern != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              '${l10n.pyqPatternLabel}. ${l10n.pyqPatternNote}',
              key: const Key('mock.patternLabel'),
              style: text.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        const SizedBox(height: 6),
        Text(
          l10n.paperSummary(
            paper.items.length,
            (paper.items.length * bp.marksPerQuestion).round(),
            (paper.durationSeconds / 60).ceil(),
          ),
          key: const Key('mock.summary'),
        ),
        Text(l10n.mockMarksEach(fmtMarks(bp.marksPerQuestion))),
        Text(
          bp.negativeMark > 0
              ? l10n.mockNegative(fmtMarks(bp.negativeMark))
              : l10n.mockNoNegative,
          style: TextStyle(
            color: bp.negativeMark > 0
                ? Theme.of(context).colorScheme.error
                : null,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              for (final (i, sec) in bp.sections.indexed)
                ListTile(
                  dense: true,
                  title: Text(
                    l10n.mockSectionOf(i + 1, sec.name.resolve(lang)),
                  ),
                  trailing: Text(
                    '${paper.sectionItems(i).length}/${sec.questions}',
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (widget.pattern == null)
          Text(l10n.mockFresh(paper.fresh), key: const Key('mock.fresh')),
        if (paper.repeats > 0) Text(l10n.mockRepeats(paper.repeats)),
        if (!paper.isFull && paper.items.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              l10n.mockShort(paper.items.length, bp.questionCount),
              key: const Key('mock.short'),
              style: text.bodySmall,
            ),
          ),
        const SizedBox(height: 12),
        Text(l10n.mockRules, style: text.bodySmall),
        const SizedBox(height: 16),
        if (paper.items.isEmpty)
          Text(l10n.mockEmpty, key: const Key('mock.empty'))
        else if (!ref.watch(premiumUnlockedProvider) && !(widget.pattern == 1))
          FilledButton.icon(
            key: const Key('mock.locked'),
            onPressed: () => context.push(AppRoutes.premium),
            icon: const Icon(Icons.workspace_premium_rounded),
            label: Text('${l10n.premiumMockLocked} · ${l10n.premiumUnlock}'),
          )
        else
          FilledButton.icon(
            key: const Key('mock.start'),
            onPressed: _start,
            icon: const Icon(Icons.timer_outlined),
            label: Text(l10n.mockStart),
          ),
        if (history != null && history.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(l10n.mockHistory, style: text.titleMedium),
          for (final h in history)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              key: Key('mock.past.${h.id}'),
              onTap: () =>
                  context.push(AppRoutes.analysis(widget.examId, testId: h.id)),
              title: Text(h.title),
              subtitle: Text(
                l10n.resultBreakdown(h.correct, h.wrong, h.skipped),
              ),
              trailing: Text(
                l10n.mockScore(fmtMarks(h.score), fmtMarks(h.maxScore)),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
        ],
      ],
    );
  }

  Widget _question(AppLocalizations l10n, String lang, MockSession s) {
    final item = s.current;
    final q = item.question;
    final chosen = s.answerAt(s.index);
    final bp = s.paper.blueprint;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        LinearProgressIndicator(value: s.answeredCount / s.length),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.mockSectionOf(
                  item.section + 1,
                  bp.sections[item.section].name.resolve(lang),
                ),
                style: text.labelMedium,
              ),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.questionOf(s.index + 1, s.length),
                      key: const Key('mock.progress'),
                      style: text.labelLarge,
                    ),
                  ),
                  TextButton.icon(
                    key: const Key('mock.palette'),
                    onPressed: () => _showPalette(l10n, lang, s),
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: Text(l10n.mockPalette),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(q.text, style: text.titleMedium),
              const SizedBox(height: 12),
              for (var o = 0; o < q.options.length; o++)
                Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  color: chosen == o
                      ? Theme.of(context).colorScheme.primary
                            .withValues(alpha: .14)
                      : null,
                  shape: chosen == o
                      ? RoundedRectangleBorder(
                          side: BorderSide(
                            color: Theme.of(context).colorScheme.primary,
                            width: 1.5,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        )
                      : null,
                  child: ListTile(
                    key: Key('mock.option.$o'),
                    leading: CircleAvatar(
                      radius: 14,
                      backgroundColor: chosen == o ? Brand.blue : null,
                      foregroundColor: chosen == o ? Colors.white : null,
                      child: Text(String.fromCharCode(65 + o)),
                    ),
                    title: Text(q.options[o]),
                    onTap: () => setState(() => s.select(o)),
                  ),
                ),
            ],
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
            child: Column(
              children: [
                Row(
                  children: [
                    TextButton(
                      key: const Key('mock.mark'),
                      onPressed: () => setState(s.toggleMark),
                      child: Text(
                        s.isMarked(s.index) ? l10n.mockUnmark : l10n.mockMark,
                      ),
                    ),
                    TextButton(
                      key: const Key('mock.clear'),
                      onPressed: chosen < 0 ? null : () => setState(s.clear),
                      child: Text(l10n.mockClear),
                    ),
                    const Spacer(),
                    FilledButton.tonal(
                      key: const Key('mock.submit'),
                      onPressed: _confirmSubmit,
                      child: Text(l10n.mockSubmit),
                    ),
                  ],
                ),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: s.index == 0
                          ? null
                          : () => setState(s.previous),
                      child: Text(l10n.previous),
                    ),
                    const Spacer(),
                    FilledButton(
                      key: const Key('mock.next'),
                      onPressed: s.index == s.length - 1
                          ? null
                          : () => setState(s.next),
                      child: Text(l10n.next),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showPalette(AppLocalizations l10n, String lang, MockSession s) {
    Color bg(PaletteState st) => switch (st) {
      PaletteState.answered => const Color(0xFF2E9E5B),
      PaletteState.notAnswered => const Color(0xFFD9534F),
      PaletteState.notVisited => const Color(0xFFE0E0E0),
      PaletteState.marked => const Color(0xFF7A4CC2),
      PaletteState.answeredMarked => const Color(0xFF7A4CC2),
    };
    Widget legend(Color c, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, color: c),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(c).height * 0.7,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 6,
                children: [
                  legend(bg(PaletteState.answered), l10n.palAnswered),
                  legend(bg(PaletteState.notAnswered), l10n.palNotAnswered),
                  legend(bg(PaletteState.notVisited), l10n.palNotVisited),
                  legend(bg(PaletteState.marked), l10n.palMarked),
                ],
              ),
              for (final (si, sec) in s.paper.blueprint.sections.indexed)
                if (s.paper.sectionItems(si).isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 14, bottom: 6),
                    child: Text(
                      l10n.mockSectionOf(si + 1, sec.name.resolve(lang)),
                    ),
                  ),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final i in s.paper.sectionItems(si))
                        InkWell(
                          key: Key('mock.pal.$i'),
                          onTap: () {
                            Navigator.pop(c);
                            setState(() => s.goTo(i));
                          },
                          child: Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: bg(s.stateOf(i)),
                              shape:
                                  s.stateOf(i) == PaletteState.marked ||
                                      s.stateOf(i) ==
                                          PaletteState.answeredMarked
                                  ? BoxShape.circle
                                  : BoxShape.rectangle,
                              border: i == s.index
                                  ? Border.all(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                      width: 2,
                                    )
                                  : null,
                            ),
                            child: Text(
                              '${i + 1}',
                              style: TextStyle(
                                color: s.stateOf(i) == PaletteState.notVisited
                                    ? Colors.black87
                                    : Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _results(AppLocalizations l10n, String lang, MockSession s) {
    final r = s.result!;
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          l10n.mockScore(fmtMarks(r.score), fmtMarks(r.maxScore)),
          key: const Key('mock.score'),
          style: text.headlineMedium?.copyWith(fontWeight: FontWeight.w800),
          textAlign: TextAlign.center,
        ),
        Text(
          l10n.resultBreakdown(r.correct, r.wrong, r.skipped),
          textAlign: TextAlign.center,
        ),
        Text(
          '${l10n.mockAccuracy((r.accuracy * 100).round())} · '
          '${l10n.mockTimeTaken(_fmtTime(r.timeTakenSeconds))}',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        switch (_save) {
          _Save.saving => Text(l10n.saving, textAlign: TextAlign.center),
          _Save.saved => Text(
            l10n.savedToHistory,
            key: const Key('mock.saved'),
            textAlign: TextAlign.center,
          ),
          _Save.failed => Column(
            children: [
              Text(
                l10n.saveFailed,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              TextButton(onPressed: _persist, child: Text(l10n.retry)),
            ],
          ),
          _Save.idle => const SizedBox.shrink(),
        },
        const Divider(height: 28),
        Text(l10n.mockAnalysis, style: text.titleMedium),
        for (final sec in r.sections)
          Card(
            margin: const EdgeInsets.only(top: 10),
            child: ListTile(
              title: Text(sec.name.resolve(lang)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.resultBreakdown(sec.correct, sec.wrong, sec.skipped),
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: sec.maxScore == 0
                        ? 0
                        : (sec.score / sec.maxScore).clamp(0, 1),
                  ),
                  Text(l10n.mockAccuracy((sec.accuracy * 100).round())),
                ],
              ),
              trailing: Text(
                '${fmtMarks(sec.score)}/${fmtMarks(sec.maxScore)}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        const Divider(height: 28),
        Text(l10n.review, style: text.titleMedium),
        for (var i = 0; i < s.length; i++)
          _MockReview(
            number: i + 1,
            question: s.paper.items[i].question,
            chosen: r.answers[i],
          ),
        const SizedBox(height: 16),
        FilledButton(
          key: const Key('mock.done'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.done),
        ),
      ],
    );
  }
}

class _MockReview extends StatelessWidget {
  const _MockReview({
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
    return ExpansionTile(
      leading: chosen < 0
          ? const Icon(Icons.remove_circle_outline)
          : ok
          ? const Icon(Icons.check_circle, color: Colors.green)
          : Icon(Icons.cancel, color: Theme.of(context).colorScheme.error),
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
