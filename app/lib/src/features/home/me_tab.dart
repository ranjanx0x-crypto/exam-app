import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../content/content_providers.dart';
import '../study/study_providers.dart';
import 'home_screen.dart';

/// Profile: stats, language, exams, settings.
class MeTab extends ConsumerWidget {
  const MeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final user = ref.watch(authStateProvider).value;
    final profile = ref.watch(userProfileProvider).value;
    final exams = ref.watch(examsProvider).value ?? const [];
    final stats = learnerStats(ref);
    final goal = ref.watch(activeGoalProvider);
    final parked = ref.watch(parkedExamIdsProvider);
    final name = user?.displayName ?? '';
    final photo = user?.photoUrl ?? '';

    Widget stat(IconData icon, Color c, String v, String label) => Expanded(
      child: Column(
        children: [
          Icon(icon, color: c),
          const SizedBox(height: 2),
          Text(
            v,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        BrandHeader(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 56),
          child: Row(
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: Brand.gold,
                backgroundImage: photo.isEmpty ? null : NetworkImage(photo),
                child: photo.isEmpty
                    ? Text(
                        name.isEmpty ? '?' : name[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Brand.blueDeep,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      key: const Key('me.name'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      user?.email ?? '',
                      style: const TextStyle(color: Color(0xFFD5E0F7)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -36),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        stat(
                          Icons.local_fire_department_rounded,
                          const Color(0xFFE8590C),
                          '${stats.streak}',
                          l10n.statDayStreak,
                        ),
                        stat(
                          Icons.fact_check_rounded,
                          Theme.of(context).colorScheme.primary,
                          '${stats.tests}',
                          l10n.statTests,
                        ),
                        stat(
                          Icons.track_changes_rounded,
                          const Color(0xFF1B8A5A),
                          stats.accuracy == null ? '–' : '${stats.accuracy}%',
                          l10n.statAccuracy,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const TintIcon(Icons.translate_rounded, size: 32),
                            const SizedBox(width: 10),
                            Text(
                              l10n.settingsLanguage,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: SegmentedButton<String>(
                            key: const Key('me.language'),
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(value: 'or', label: Text('ଓଡ଼ିଆ')),
                              ButtonSegment(
                                value: 'en',
                                label: Text('English'),
                              ),
                            ],
                            selected: {lang == 'or' ? 'or' : 'en'},
                            onSelectionChanged: (s) => ref
                                .read(settingsControllerProvider.notifier)
                                .setLocale(Locale(s.first)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        key: const Key('me.analysis'),
                        leading: const TintIcon(
                          Icons.insights_rounded,
                          tint: 3,
                        ),
                        title: Text(l10n.analysisTitle),
                        subtitle: Text(l10n.analysisSub),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(
                          goal == null
                              ? AppRoutes.goals
                              : AppRoutes.analysis(goal),
                        ),
                      ),
                      ListTile(
                        key: const Key('me.exams'),
                        leading: const TintIcon(Icons.flag_rounded, tint: 1),
                        title: Text(l10n.myExams),
                        subtitle: Text(
                          [
                            for (final id
                                in (profile?.goalExams ?? const <String>[])
                                    .where((id) => !parked.contains(id)))
                              exams
                                      .where((e) => e.id == id)
                                      .firstOrNull
                                      ?.name
                                      .resolve(lang) ??
                                  id,
                          ].join(', '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.goals),
                      ),
                      if (profile?.dailyMinutes != null)
                        ListTile(
                          leading: const TintIcon(Icons.timer_rounded, tint: 4),
                          title: Text(l10n.dailyGoal(profile!.dailyMinutes!)),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () => context.push(AppRoutes.goals),
                        ),
                      ListTile(
                        key: const Key('me.premium'),
                        leading: const TintIcon(
                          Icons.workspace_premium_rounded,
                          tint: 1,
                        ),
                        title: Text(l10n.mePremium),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.premium),
                      ),
                      ListTile(
                        key: const Key('me.settings'),
                        leading: const TintIcon(
                          Icons.settings_rounded,
                          tint: 2,
                        ),
                        title: Text(l10n.settingsTitle),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => context.push(AppRoutes.settings),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
