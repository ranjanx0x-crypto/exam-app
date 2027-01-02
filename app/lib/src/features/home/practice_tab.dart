import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../premium/ads.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../mock/mock_providers.dart';
import '../study/study_providers.dart';
import 'home_screen.dart';
import 'tab_header.dart';

/// Practice centre: four practice modes, weak areas, streak banner.
class PracticeTab extends ConsumerWidget {
  const PracticeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final goal = ref.watch(activeGoalProvider);
    final weak = goal == null
        ? const <WeakTopic>[]
        : ref.watch(weakTopicsProvider((examId: goal, oldTests: false)));
    final stats = learnerStats(ref);
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        TabHeader(title: l10n.practiceTitle),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: .95,
                children: [
                  _ModeCard(
                    id: 'listen',
                    color: const Color(0xFF1565C0),
                    icon: Icons.headphones_rounded,
                    title: l10n.listen,
                    subtitle: l10n.listenSub,
                    onTap: goal == null
                        ? () => context.push(AppRoutes.goals)
                        : () => context.push(AppRoutes.listen(goal)),
                  ),
                  _ModeCard(
                    id: 'mock',
                    color: const Color(0xFF2E9E5B),
                    icon: Icons.timer_rounded,
                    title: l10n.fullTest,
                    subtitle: l10n.fullTestSub,
                    onTap: goal == null
                        ? () => context.push(AppRoutes.goals)
                        : () => context.push(AppRoutes.mock(goal)),
                  ),
                  _ModeCard(
                    id: 'papers',
                    color: const Color(0xFFE8590C),
                    icon: Icons.history_edu_rounded,
                    title: l10n.actionPapers,
                    subtitle: l10n.papersSub,
                    onTap: goal == null
                        ? () => context.push(AppRoutes.goals)
                        : () => context.push(AppRoutes.pyq(goal)),
                  ),
                  _ModeCard(
                    id: 'topic',
                    color: const Color(0xFF7B3FC4),
                    icon: Icons.topic_rounded,
                    title: l10n.topicPractice,
                    subtitle: l10n.topicPracticeSub,
                    onTap: goal == null
                        ? () => context.push(AppRoutes.goals)
                        : () => context.push(AppRoutes.exam(goal)),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Card(
                color: const Color(0xFFE3F4EF),
                child: ListTile(
                  key: const Key('practice.weak'),
                  onTap: () => context.push(
                    goal == null ? AppRoutes.goals : AppRoutes.analysis(goal),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                    color: Color(0xFF0F6B57),
                  ),
                  leading: const Icon(
                    Icons.insights_rounded,
                    color: Color(0xFF0F6B57),
                    size: 30,
                  ),
                  title: Text(
                    l10n.weakAreas,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F6B57),
                    ),
                  ),
                  subtitle: Text(
                    weak.isEmpty ? l10n.weakNone : l10n.analysisSub,
                    style: const TextStyle(color: Color(0xFF0F6B57)),
                  ),
                ),
              ),
              if (weak.isNotEmpty) ...[
                const SizedBox(height: 8),
                for (final w in weak.take(5))
                  WeakTile(topic: w.topic, tally: w.tally),
              ],
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  key: const Key('practice.doubt'),
                  leading: Icon(
                    Icons.live_help_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 30,
                  ),
                  title: Text(
                    l10n.doubtTitle,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(l10n.doubtSub),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push(AppRoutes.doubts()),
                ),
              ),
              const SizedBox(height: 12),
              Container(
                key: const Key('practice.keepGoing'),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Brand.goldSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.emoji_events_rounded,
                      color: Color(0xFFB7791F),
                      size: 40,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.keepGoing,
                            style: text.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: Brand.onGold,
                            ),
                          ),
                          Text(
                            l10n.keepGoingBody,
                            style: const TextStyle(color: Brand.onGold),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      children: [
                        const Icon(
                          Icons.local_fire_department_rounded,
                          color: Color(0xFFE8590C),
                        ),
                        Text(
                          '${stats.streak}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: Brand.onGold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Center(child: AdBanner()),
      ],
    );
  }
}

class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.id,
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String id;
  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Material(
      color: color,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        key: Key('practice.$id'),
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: Colors.white, size: 28),
              ),
              const Spacer(),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xE6FFFFFF), fontSize: 12),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  l10n.start,
                  style: TextStyle(color: color, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
