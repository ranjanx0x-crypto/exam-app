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
import '../mock/mock_providers.dart';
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
    final parked = ref.watch(parkedExamIdsProvider);
    final goals = [
      for (final id
          in ref.watch(userProfileProvider).value?.goalExams ??
              const <String>[])
        if (!parked.contains(id)) id,
    ];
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
  final mocks = ref.watch(recentMocksProvider).value ?? const [];
  final today = dayString(ref.watch(clockProvider)());
  // Right answers out of those attempted, as on the full test result page.
  final all = [
    for (final a in attempts) Tally(correct: a.correct, wrong: a.wrong),
    for (final m in mocks) Tally(correct: m.correct, wrong: m.wrong),
  ].fold(const Tally(), (s, t) => s + t);
  return (
    streak: profile == null
        ? 0
        : currentStreak(profile.streakDays, profile.lastStudyDate, today),
    accuracy: all.attempted == 0 ? null : all.pct,
    tests: attempts.length + mocks.length,
  );
}

/// First page: pick an exam, then what to do for it. Kept to about one
/// screen on purpose; details live in the other tabs.
class HomeTab extends ConsumerWidget {
  const HomeTab({super.key, required this.onOpenTab});

  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final name = ref.watch(authStateProvider).value?.displayName ?? '';
    final firstName = name.split(' ').first;
    final goal = ref.watch(activeGoalProvider);
    final plan = goal == null ? null : ref.watch(dailyPlanProvider(goal));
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
            padding: const EdgeInsets.fromLTRB(20, 6, 8, 14),
            child: Row(
              children: [
                const Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: BrandLogo(size: 24),
                  ),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  firstName.isEmpty
                      ? l10n.homeGreetingNoName
                      : l10n.homeGreeting(firstName),
                  key: const Key('home.welcome'),
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(l10n.homeChooseExam, style: text.bodyMedium),
                const SizedBox(height: 10),
                _ExamChooser(active: goal),
                if (goal != null) ...[
                  const SizedBox(height: 16),
                  _HomeGrid(examId: goal, onOpenTab: onOpenTab),
                  const SizedBox(height: 10),
                  const _GkCard(),
                  const SizedBox(height: 10),
                  switch (plan!) {
                    AsyncData(:final value) => _TodayPlanCard(plan: value),
                    AsyncError() => Text(l10n.loadFailed),
                    _ => const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  },
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Short name on the exam tiles; null for exams without one.
String? shortExamName(String examId) {
  for (final (part, name) in const [
    ('opsc-assistant-section', 'OPSC ASO'),
    ('osssc-revenue', 'OSSSC RI'),
    ('osssc-', 'OSSSC CRE'),
    ('ossc-', 'OSSC CGL'),
    ('odisha-police-constable', 'Constable'),
    ('odisha-police-', 'Police SI'),
    ('odisha-civil-', 'OPSC OCS'),
    ('ssc-combined-graduate', 'SSC CGL'),
    ('ssc-combined-higher', 'SSC CHSL'),
    ('rrb-', 'RRB NTPC'),
    ('ibps-clerk', 'IBPS Clerk'),
    ('ibps-rrb-officer', 'RRB Officer'),
    ('ibps-rrb-office-assistant', 'RRB Assistant'),
    ('ibps-', 'IBPS PO'),
    ('sbi-junior-associate', 'SBI Clerk'),
    ('sbi-', 'SBI PO'),
    ('rbi-assistant', 'RBI Assistant'),
  ]) {
    if (examId.startsWith(part)) return name;
  }
  return null;
}

IconData _examIcon(String examId) => switch (examId) {
  _ when examId.startsWith('odisha-police') => Icons.local_police_rounded,
  _ when examId.startsWith('odisha-civil') => Icons.account_balance_rounded,
  _ when examId.startsWith('opsc-') => Icons.apartment_rounded,
  _ when examId.startsWith('osssc-revenue') => Icons.landscape_rounded,
  _ when examId.startsWith('rrb-') => Icons.train_rounded,
  _ when examId.startsWith('ibps-') => Icons.savings_rounded,
  _ when examId.startsWith('sbi-') => Icons.savings_rounded,
  _ when examId.startsWith('rbi-') => Icons.savings_rounded,
  _ when examId.startsWith('ssc-') => Icons.public_rounded,
  _ => Icons.temple_hindu_rounded,
};

/// Who runs the exam: the groups of the exam chooser, in this order.
const _boards = [
  ('opsc', 'OPSC', ''),
  ('ossc', 'OSSC', ''),
  ('osssc', 'OSSSC', ''),
  ('police', 'Odisha Police', 'ଓଡ଼ିଶା ପୋଲିସ'),
  ('ssc', 'SSC', ''),
  ('railway', 'Railway', 'ରେଳବାଇ'),
  ('bank', 'Bank', 'ବ୍ୟାଙ୍କ'),
  ('other', 'Other exams', 'ଅନ୍ୟ ପରୀକ୍ଷା'),
];

/// Group id of an exam (see [_boards]).
String examBoard(String examId) => switch (examId) {
  _ when examId.startsWith('opsc') => 'opsc',
  _ when examId.startsWith('odisha-civil') => 'opsc',
  _ when examId.startsWith('osssc') => 'osssc',
  _ when examId.startsWith('ossc') => 'ossc',
  _ when examId.startsWith('odisha-police') => 'police',
  _ when examId.startsWith('ssc') => 'ssc',
  _ when examId.startsWith('rrb') => 'railway',
  _ when examId.startsWith('ibps') => 'bank',
  _ when examId.startsWith('sbi-') => 'bank',
  _ when examId.startsWith('rbi-') => 'bank',
  _ => 'other',
};

/// Group buttons (OPSC, OSSC, OSSSC ...), then the exams of the open group.
/// Opens on the group of the chosen exam.
class _ExamChooser extends ConsumerStatefulWidget {
  const _ExamChooser({required this.active});
  final String? active;

  @override
  ConsumerState<_ExamChooser> createState() => _ExamChooserState();
}

class _ExamChooserState extends ConsumerState<_ExamChooser> {
  String? _board;

  Future<void> _select(BuildContext context, WidgetRef ref, String id) async {
    final profile = ref.read(userProfileProvider).value;
    final uid = ref.read(authStateProvider).value?.uid;
    ref.read(selectedGoalProvider.notifier).select(id);
    if (uid == null || profile == null || profile.goalExams.contains(id)) {
      return;
    }
    final msg = AppLocalizations.of(context).saveFailedRetry;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(userProfileRepositoryProvider)
          .saveGoals(
            uid,
            examIds: [...profile.goalExams, id],
            dailyMinutes: profile.dailyMinutes ?? 30,
          );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.active;
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final all = ref.watch(examsProvider);
    final exams = [
      for (final c in ExamCategory.values)
        if (offeredCategories.contains(c))
          for (final e in all.value ?? const <Exam>[])
            if (e.category == c) e,
    ];
    if (exams.isEmpty) {
      return all.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Text(all.hasError ? l10n.loadFailed : l10n.goalsNoExams);
    }
    final groups = [
      for (final b in _boards)
        if (exams.any((e) => examBoard(e.id) == b.$1)) b,
    ];
    final wanted =
        _board ??
        (exams.any((e) => e.id == active) ? examBoard(active!) : null);
    final open = groups.any((g) => g.$1 == wanted) ? wanted : groups.first.$1;
    final tiles = LayoutBuilder(
      builder: (context, box) {
        const gap = 8.0;
        final width = (box.maxWidth - 3 * gap) / 4;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final e in exams.where((e) => examBoard(e.id) == open))
              SizedBox(
                width: width,
                height: 84,
                child: _ExamTile(
                  key: Key('home.exam.${e.id}'),
                  icon: _examIcon(e.id),
                  label: shortExamName(e.id) ?? e.name.resolve(lang),
                  selected: e.id == active,
                  onTap: () => _select(context, ref, e.id),
                ),
              ),
          ],
        );
      },
    );
    return Column(
      key: const Key('home.goalCard'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (groups.length > 1) ...[
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final (id, en, or) in groups)
                ChoiceChip(
                  key: Key('home.board.$id'),
                  label: Text(lang == 'or' && or.isNotEmpty ? or : en),
                  selected: id == open,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _board = id),
                ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        tiles,
      ],
    );
  }
}

class _ExamTile extends StatelessWidget {
  const _ExamTile({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? Brand.blue : Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: selected
            ? BorderSide.none
            : BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: selected
                    ? Brand.gold
                    : Theme.of(context).colorScheme.primary,
                size: 26,
              ),
              const SizedBox(height: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    height: 1.15,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Six buttons for the chosen exam, three in a row.
class _HomeGrid extends StatelessWidget {
  const _HomeGrid({required this.examId, required this.onOpenTab});
  final String examId;
  final ValueChanged<int> onOpenTab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    void go(String route) => context.push(route);
    final items = [
      (
        'lessons',
        Icons.menu_book_rounded,
        l10n.homeLessons,
        () => onOpenTab(1),
      ),
      (
        'mock',
        Icons.timer_rounded,
        l10n.fullTest,
        () => go(AppRoutes.mock(examId)),
      ),
      (
        'topics',
        Icons.quiz_rounded,
        l10n.homeTopicTests,
        () => go(AppRoutes.exam(examId)),
      ),
      (
        'papers',
        Icons.picture_as_pdf_rounded,
        l10n.actionPapers,
        () => go(AppRoutes.pyq(examId)),
      ),
      (
        'listen',
        Icons.headphones_rounded,
        l10n.listen,
        () => go(AppRoutes.listen(examId)),
      ),
      (
        'updates',
        Icons.campaign_rounded,
        l10n.updatesTitle,
        () => onOpenTab(3),
      ),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        const gap = 10.0;
        final width = (box.maxWidth - 2 * gap) / 3;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (i, (id, icon, label, onTap)) in items.indexed)
              SizedBox(
                width: width,
                height: 104,
                child: Card(
                  margin: EdgeInsets.zero,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: Key('home.action.$id'),
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          TintIcon(icon, tint: i % 5, size: 44),
                          const SizedBox(height: 8),
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                height: 1.15,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Opens daily current affairs, daily GK and the Odisha GK book.
class _GkCard extends StatelessWidget {
  const _GkCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        key: const Key('home.gk'),
        leading: const TintIcon(Icons.newspaper_rounded, tint: 2, size: 44),
        title: Text(
          l10n.gkTitle,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(l10n.gkSubtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => context.push(AppRoutes.gk),
      ),
    );
  }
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
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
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
            // Only the next step here; the full list is in Lessons.
            for (final t in plan.today.where((t) => !t.done).take(1))
              _PlanTopicRow(topic: t),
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
  const WeakTile({super.key, required this.topic, this.tally});

  /// Result in full tests; null shows the best topic-test score.
  final Tally? tally;
  final PlanTopic topic;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final pct = tally?.pct ?? topic.progress?.bestPct ?? 0;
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
