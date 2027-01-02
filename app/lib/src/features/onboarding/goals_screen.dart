import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../content/content_providers.dart';
import '../home/home_screen.dart' show categoryLabel;

IconData categoryIcon(ExamCategory c) => switch (c) {
  ExamCategory.odishaState => Icons.temple_hindu_rounded,
  ExamCategory.centralGovt => Icons.account_balance_rounded,
  ExamCategory.entrance => Icons.science_rounded,
  ExamCategory.schoolBoard => Icons.workspace_premium_rounded,
  ExamCategory.other => Icons.school_rounded,
};

/// "What are you preparing for?" – goal exams + daily study time.
/// Required once after onboarding; later opened from Home/Me to edit.
class GoalsScreen extends ConsumerStatefulWidget {
  const GoalsScreen({super.key, this.onboarding = false});
  final bool onboarding;

  @override
  ConsumerState<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends ConsumerState<GoalsScreen> {
  Set<String>? _picked;
  int? _minutes;
  bool _busy = false;
  String? _error;

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final uid = ref.read(authStateProvider).value?.uid;
    final picked = _picked ?? const {};
    // Parked exams are hidden here but not forgotten.
    final parked = (ref.read(userProfileProvider).value?.goalExams ?? const [])
        .where(ref.read(parkedExamIdsProvider).contains);
    if (picked.isEmpty || uid == null) {
      setState(() => _error = l10n.goalsPickOne);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(userProfileRepositoryProvider)
          .saveGoals(
            uid,
            examIds: {...picked, ...parked}.toList(),
            dailyMinutes: _minutes ?? 30,
          );
      // Onboarding: the router moves on once the profile updates.
      if (mounted && !widget.onboarding && context.canPop()) context.pop();
    } catch (_) {
      if (mounted) setState(() => _error = l10n.saveFailedRetry);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    final profile = ref.watch(userProfileProvider).value;
    final exams = ref.watch(examsProvider);
    final parked = ref.watch(parkedExamIdsProvider);
    if (_picked == null && profile != null && exams.hasValue) {
      _picked = profile.goalExams.toSet().difference(parked);
    }
    _minutes ??= profile?.dailyMinutes;
    final picked = _picked ?? const <String>{};
    final minutes = _minutes ?? 30;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.onboarding,
        title: widget.onboarding
            ? const BrandLogo(size: 20, onDark: false)
            : Text(l10n.myExams),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(l10n.goalsTitle, style: text.headlineSmall),
          const SizedBox(height: 6),
          Text(l10n.goalsSubtitle, style: text.bodyMedium),
          const SizedBox(height: 16),
          switch (exams) {
            AsyncData(:final value) when value.isEmpty => Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(l10n.goalsNoExams, key: const Key('goals.empty')),
            ),
            AsyncData(value: final all) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, c, value) in [
                  for (final (i, c) in ExamCategory.values.indexed)
                    (
                      i,
                      c,
                      [
                        for (final e in all)
                          if (e.category == c && offeredCategories.contains(c))
                            e,
                      ],
                    ),
                ])
                  if (value.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 8),
                      child: Row(
                        key: Key('goals.category.${c.id}'),
                        children: [
                          TintIcon(categoryIcon(c), tint: i, size: 32),
                          const SizedBox(width: 10),
                          Text(categoryLabel(l10n, c), style: text.titleSmall),
                        ],
                      ),
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final e in value)
                          FilterChip(
                            key: Key('goals.exam.${e.id}'),
                            label: Text(e.name.resolve(lang)),
                            selected: picked.contains(e.id),
                            selectedColor: Brand.blue,
                            checkmarkColor: Colors.white,
                            labelStyle: TextStyle(
                              color: picked.contains(e.id)
                                  ? Colors.white
                                  : null,
                            ),
                            onSelected: _busy
                                ? null
                                : (on) => setState(() {
                                    _error = null;
                                    _picked = {...picked};
                                    on
                                        ? _picked!.add(e.id)
                                        : _picked!.remove(e.id);
                                  }),
                          ),
                      ],
                    ),
                  ],
              ],
            ),
            AsyncError() => Text(l10n.loadFailed),
            _ => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          },
          const SizedBox(height: 28),
          Row(
            children: [
              const TintIcon(Icons.schedule_rounded, tint: 1, size: 32),
              const SizedBox(width: 10),
              Text(l10n.goalsDailyTime, style: text.titleSmall),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final m in const [30, 60, 90]) ...[
                Expanded(
                  child: _MinutesCard(
                    key: Key('goals.minutes.$m'),
                    label: l10n.minutesShort(m),
                    selected: minutes == m,
                    onTap: () => setState(() => _minutes = m),
                  ),
                ),
                if (m != 90) const SizedBox(width: 10),
              ],
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            Text(
              _error!,
              key: const Key('goals.error'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            key: const Key('goals.save'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: _busy ? null : _save,
            child: _busy
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Text(
                    picked.isEmpty
                        ? l10n.goalsStart
                        : '${l10n.goalsStart} · ${l10n.goalsSelected(picked.length)}',
                  ),
          ),
        ),
      ),
    );
  }
}

class _MinutesCard extends StatelessWidget {
  const _MinutesCard({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? Brand.gold : Theme.of(context).cardTheme.color,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: selected
          ? BorderSide.none
          : BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Icon(
              Icons.timer_outlined,
              color: selected
                  ? Brand.onGold
                  : Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? Brand.onGold : null,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
