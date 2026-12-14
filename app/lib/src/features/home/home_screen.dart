import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../content/content_providers.dart';
import '../study/study_providers.dart';
import 'learn_tab.dart';
import 'me_tab.dart';
import 'practice_tab.dart';
import 'updates_tab.dart';

String categoryLabel(AppLocalizations l10n, ExamCategory c) => switch (c) {
  ExamCategory.odishaState => l10n.categoryOdishaState,
  ExamCategory.centralGovt => l10n.categoryCentralGovt,
  ExamCategory.entrance => l10n.categoryEntrance,
  ExamCategory.schoolBoard => l10n.categorySchoolBoard,
  ExamCategory.other => l10n.categoryOther,
};

/// Honest placeholder for features without a backend yet.
void showComingSoon(BuildContext context, String feature) {
  final l10n = AppLocalizations.of(context);
  showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('comingSoon'),
      icon: const Icon(Icons.rocket_launch_rounded, color: Brand.gold),
      title: Text(l10n.comingSoonTitle(feature)),
      content: Text(l10n.comingSoonBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.ok),
        ),
      ],
    ),
  );
}

/// Signed-in shell: Home, Learn, Practice, Updates, Profile.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _tab = 0;

  void _go(int tab) => setState(() => _tab = tab);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    NavigationDestination dest(
      String id,
      IconData off,
      IconData on,
      String l,
    ) => NavigationDestination(
      key: Key('nav.$id'),
      icon: Icon(off),
      selectedIcon: Icon(on),
      label: l,
    );
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          HomeTab(onOpenTab: _go),
          const LearnTab(),
          const PracticeTab(),
          const UpdatesTab(),
          const MeTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        key: const Key('home.nav'),
        selectedIndex: _tab,
        onDestinationSelected: _go,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: [
          dest('home', Icons.home_outlined, Icons.home_rounded, l10n.navHome),
          dest(
            'learn',
            Icons.menu_book_outlined,
            Icons.menu_book_rounded,
            l10n.navLearn,
          ),
          dest(
            'practice',
            Icons.edit_note_outlined,
            Icons.edit_note_rounded,
            l10n.navPractice,
          ),
          dest(
            'updates',
            Icons.campaign_outlined,
            Icons.campaign_rounded,
            l10n.navUpdates,
          ),
          dest(
            'me',
            Icons.person_outline_rounded,
            Icons.person_rounded,
            l10n.navProfile,
          ),
        ],
      ),
    );
  }
}

/// Exam picker shared by tabs: name + menu to switch goal exams.
class GoalSwitcher extends ConsumerWidget {
  const GoalSwitcher(this.examId, {super.key, this.dense = false});
  final String examId;
  final bool dense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final goals = ref.watch(userProfileProvider).value?.goalExams ?? const [];
    final exams = ref.watch(examsProvider).value ?? const [];
    String name(String id) =>
        exams.where((e) => e.id == id).firstOrNull?.name.resolve(lang) ?? id;
    return PopupMenuButton<String>(
      key: const Key('goalSwitcher'),
      tooltip: l10n.myExams,
      onSelected: (id) => id.isEmpty
          ? context.push(AppRoutes.goals)
          : ref.read(selectedGoalProvider.notifier).select(id),
      itemBuilder: (_) => [
        for (final g in goals)
          CheckedPopupMenuItem(
            value: g,
            checked: g == examId,
            child: Text(name(g)),
          ),
        const PopupMenuDivider(),
        PopupMenuItem(
          key: const Key('goalSwitcher.change'),
          value: '',
          child: Text(l10n.changeExams),
        ),
      ],
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: dense ? 6 : 10),
        decoration: BoxDecoration(
          color: Brand.blueSoft,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                name(examId),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Brand.blue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Icon(Icons.expand_more_rounded, color: Brand.blue),
          ],
        ),
      ),
    );
  }
}

class NoGoal extends StatelessWidget {
  const NoGoal({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const TintIcon(Icons.flag_rounded, size: 64),
          const SizedBox(height: 16),
          Text(l10n.goalsTitle, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(
            key: const Key('home.pickGoals'),
            onPressed: () => context.push(AppRoutes.goals),
            child: Text(l10n.myExams),
          ),
        ],
      ),
    );
  }
}

/// Learner stats shared by Home and Profile.
({int streak, int? accuracy, int tests}) learnerStats(WidgetRef ref) {
  final profile = ref.watch(userProfileProvider).value;
  final attempts = ref.watch(recentAttemptsProvider).value ?? const [];
  final today = dayString(ref.watch(clockProvider)());
  final total = attempts.fold(0, (s, a) => s + a.total);
  final correct = attempts.fold(0, (s, a) => s + a.correct);
  return (
    streak: profile == null
        ? 0
        : currentStreak(profile.streakDays, profile.lastStudyDate, today),
    accuracy: total == 0 ? null : (correct * 100 / total).round(),
    tests: attempts.length,
  );
}

/// Personalised dashboard for the active goal exam.
class HomeTab extends ConsumerWidget {
  const HomeTab({super.key, required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final name = ref.watch(authStateProvider).value?.displayName ?? '';
    final firstName = name.split(' ').first;
    final goal = ref.watch(activeGoalProvider);
    final exams = ref.watch(examsProvider).value ?? const [];
    final exam = exams.where((e) => e.id == goal).firstOrNull;
    final plan = goal == null ? null : ref.watch(dailyPlanProvider(goal));
    final p = plan?.value;
    final stats = learnerStats(ref);
    final text = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(examsProvider);
        if (goal != null) ref.invalidate(subjectsProvider(goal));
      },
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          BrandHeader(
            padding: const EdgeInsets.fromLTRB(20, 8, 8, 56),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      const BrandLogo(size: 26),
                      const SizedBox(height: 6),
                      Text(
                        l10n.brandMotto,
                        style: const TextStyle(
                          color: Color(0xFFD5E0F7),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.temple_hindu_rounded,
                  size: 64,
                  color: Color(0x40FFFFFF),
                ),
                IconButton(
                  key: const Key('home.settings'),
                  tooltip: l10n.settingsTitle,
                  icon: const Icon(Icons.settings_outlined),
                  onPressed: () => context.push(AppRoutes.settings),
                ),
              ],
            ),
          ),
          Transform.translate(
            offset: const Offset(0, -40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Greeting + goal exam card.
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            firstName.isEmpty
                                ? l10n.homeGreetingNoName
                                : l10n.homeGreeting(firstName),
                            key: const Key('home.welcome'),
                            style: text.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Brand.blue,
                            ),
                          ),
                          Text(l10n.homeLetsPrepare, style: text.bodyMedium),
                          const SizedBox(height: 12),
                          if (goal == null)
                            const NoGoal()
                          else
                            InkWell(
                              key: const Key('home.goalCard'),
                              borderRadius: BorderRadius.circular(16),
                              onTap: () => context.push(AppRoutes.goals),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Brand.blueSoft,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Row(
                                  children: [
                                    const CircleAvatar(
                                      radius: 22,
                                      backgroundColor: Brand.blue,
                                      child: Icon(
                                        Icons.account_balance_rounded,
                                        color: Brand.gold,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            l10n.preparingFor,
                                            style: text.bodySmall,
                                          ),
                                          Text(
                                            exam?.name.resolve(lang) ?? goal,
                                            style: text.titleMedium?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              color: Brand.blue,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const CircleAvatar(
                                      radius: 14,
                                      backgroundColor: Brand.blue,
                                      child: Icon(
                                        Icons.chevron_right_rounded,
                                        size: 20,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (plan != null)
                    switch (plan) {
                      AsyncData(:final value) => _TodayPlanCard(plan: value),
                      AsyncError() => Text(l10n.loadFailed),
                      _ => const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    },
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _BigButton(
                          key: const Key('home.action.daily'),
                          icon: Icons.event_note_rounded,
                          label: l10n.actionDailyTest,
                          color: Brand.blue,
                          onTap: () =>
                              showComingSoon(context, l10n.actionDailyTest),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _BigButton(
                          key: const Key('home.action.mock'),
                          icon: Icons.local_fire_department_rounded,
                          label: l10n.actionMock,
                          color: const Color(0xFFE8590C),
                          onTap: goal == null
                              ? () => context.push(AppRoutes.goals)
                              : () => context.push(AppRoutes.mock(goal)),
                        ),
                      ),
                    ],
                  ),
                  if (goal != null) ...[
                    const SizedBox(height: 14),
                    Card(
                      color: Brand.goldSoft,
                      child: ListTile(
                        key: const Key('home.guide'),
                        leading: const Icon(
                          Icons.map_rounded,
                          color: Brand.onGold,
                          size: 30,
                        ),
                        title: Text(
                          l10n.guideTitle,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        subtitle: Text(l10n.pathTitle),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.guide(goal)),
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Card(
                    key: const Key('home.stats'),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        children: [
                          _Stat(
                            icon: Icons.track_changes_rounded,
                            color: const Color(0xFF1B8A5A),
                            value: stats.accuracy == null
                                ? '–'
                                : '${stats.accuracy}%',
                            label: l10n.statAccuracy,
                          ),
                          _Stat(
                            icon: Icons.local_fire_department_rounded,
                            color: const Color(0xFFE8590C),
                            value: '${stats.streak}',
                            label: l10n.statDayStreak,
                            keyName: 'home.streak',
                          ),
                          _Stat(
                            icon: Icons.donut_large_rounded,
                            color: Brand.blue,
                            value: '${((p?.progress ?? 0) * 100).round()}%',
                            label: l10n.statSyllabus,
                            keyName: 'home.progress',
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (p != null && p.weak.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text(l10n.needsRevision, style: text.titleMedium),
                    const SizedBox(height: 8),
                    for (final t in p.weak.take(3)) WeakTile(topic: t),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
    this.keyName,
  });
  final IconData icon;
  final Color color;
  final String value;
  final String label;
  final String? keyName;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Icon(icon, color: color, size: 26),
        const SizedBox(height: 4),
        Text(
          value,
          key: keyName == null ? null : Key(keyName!),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

class _BigButton extends StatelessWidget {
  const _BigButton({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _TodayPlanCard extends StatelessWidget {
  const _TodayPlanCard({required this.plan});
  final DailyPlan plan;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final message = plan.totalTopics == 0
        ? l10n.planEmpty
        : plan.syllabusComplete
        ? l10n.syllabusComplete
        : plan.todayComplete
        ? l10n.todayAllDone
        : l10n.todayPlanSteps;
    final n = plan.today.length;
    return Card(
      key: const Key('home.todayPlan'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.todayPlan,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (n > 0)
                  Text(
                    l10n.topicsOf(plan.todayDone, n),
                    style: const TextStyle(
                      color: Brand.blue,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
            if (n > 0) ...[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: plan.todayDone / n,
                  minHeight: 8,
                  color: Brand.gold,
                  backgroundColor: Brand.goldSoft,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(message, style: text.bodySmall),
            for (final t in plan.today) _PlanTopicRow(topic: t),
          ],
        ),
      ),
    );
  }
}

class _PlanTopicRow extends StatelessWidget {
  const _PlanTopicRow({required this.topic});
  final PlanTopic topic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final done = topic.done;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    void open() => context.push(
      AppRoutes.topic(topic.examId, topic.subject.id, topic.topic.id),
    );
    return ListTile(
      key: Key('plan.topic.${topic.topic.id}'),
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        done ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
        color: done ? const Color(0xFF1B8A5A) : muted,
        size: 28,
      ),
      title: Text(
        topic.topic.name.resolve(lang),
        style: TextStyle(
          fontWeight: FontWeight.w600,
          decoration: done ? TextDecoration.lineThrough : null,
        ),
      ),
      subtitle: Text(
        topic.subject.name.resolve(lang),
        overflow: TextOverflow.ellipsis,
      ),
      trailing: done
          ? null
          : FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size(64, 36),
                backgroundColor: Brand.gold,
                foregroundColor: Brand.onGold,
              ),
              onPressed: open,
              child: Text(l10n.start),
            ),
      onTap: open,
    );
  }
}

/// A topic scored under 60%, with its best score.
class WeakTile extends StatelessWidget {
  const WeakTile({super.key, required this.topic});
  final PlanTopic topic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final pct = topic.progress?.bestPct ?? 0;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        key: Key('weak.${topic.topic.id}'),
        leading: const TintIcon(Icons.trending_up_rounded, tint: 3),
        title: Text(topic.topic.name.resolve(lang)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct / 100,
              minHeight: 6,
              color: const Color(0xFFD85A30),
              backgroundColor: const Color(0xFFFDE8E3),
            ),
          ),
        ),
        trailing: Text(
          l10n.scorePct(pct),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        onTap: () => context.push(
          AppRoutes.topic(topic.examId, topic.subject.id, topic.topic.id),
        ),
      ),
    );
  }
}
