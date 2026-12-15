import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand.dart';
import '../../l10n/app_localizations.dart';
import '../content/content_providers.dart';
import '../study/study_providers.dart' show clockProvider;
import 'tab_header.dart';

/// Exam calendar for the student's goal exams: official dates only, each
/// with its source link (spec v2 §7). Filled by the daily content run.
class UpdatesTab extends ConsumerStatefulWidget {
  const UpdatesTab({super.key});

  @override
  ConsumerState<UpdatesTab> createState() => _UpdatesTabState();
}

class _UpdatesTabState extends ConsumerState<UpdatesTab> {
  String _filter = 'all';

  static String typeLabel(AppLocalizations l10n, ExamEventType t) =>
      switch (t) {
        ExamEventType.notification => l10n.evNotification,
        ExamEventType.lastDate => l10n.evLastDate,
        ExamEventType.exam => l10n.evExam,
        ExamEventType.admitCard => l10n.evAdmitCard,
        ExamEventType.result => l10n.evResult,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    final all = ref.watch(calendarProvider).value ?? const <ExamEvent>[];
    final exams = {for (final e in all) e.examId: e.examName.resolve(lang)};
    final shown = [
      for (final e in all)
        if (_filter == 'all' || e.examId == _filter) e,
    ];
    final today = ref.watch(clockProvider)();
    return RefreshIndicator(
      onRefresh: () => ref.refresh(calendarProvider.future),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          TabHeader(
            title: l10n.updatesTitle,
            trailing: const Icon(Icons.notifications_none_rounded),
          ),
          if (exams.length > 1)
            SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                children: [
                  for (final id in ['all', ...exams.keys])
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(id == 'all' ? l10n.filterAll : exams[id]!),
                        selected: _filter == id,
                        showCheckmark: false,
                        selectedColor: Brand.blue,
                        labelStyle: TextStyle(
                          color: _filter == id ? Colors.white : null,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => setState(() => _filter = id),
                      ),
                    ),
                ],
              ),
            ),
          if (shown.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
              child: Column(
                key: const Key('updates.soon'),
                children: [
                  const TintIcon(Icons.campaign_rounded, tint: 1, size: 88),
                  const SizedBox(height: 20),
                  Text(
                    l10n.updatesSoonTitle,
                    textAlign: TextAlign.center,
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.updatesSoonBody,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium,
                  ),
                ],
              ),
            )
          else ...[
            for (final (i, e) in shown.indexed)
              Card(
                key: Key('updates.event.$i'),
                margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                child: ListTile(
                  leading: _DateBadge(e.date, past: e.daysFrom(today) < 0),
                  title: Text(
                    e.title.resolve(lang),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${typeLabel(l10n, e.type)} · ${e.examName.resolve(lang)}'
                    '\n${_when(l10n, e.daysFrom(today))}',
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    tooltip: l10n.evSource,
                    icon: const Icon(Icons.open_in_new),
                    onPressed: () => launchUrl(
                      Uri.parse(e.sourceUrl),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.updatesPushNote, style: text.bodySmall),
            ),
          ],
        ],
      ),
    );
  }

  static String _when(AppLocalizations l10n, int d) => d == 0
      ? l10n.evToday
      : d > 0
      ? l10n.evInDays(d)
      : l10n.evDaysAgo(-d);
}

class _DateBadge extends StatelessWidget {
  const _DateBadge(this.date, {required this.past});
  final DateTime date;
  final bool past;

  static const _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  @override
  Widget build(BuildContext context) => Container(
    width: 52,
    padding: const EdgeInsets.symmetric(vertical: 4),
    decoration: BoxDecoration(
      color: past ? Colors.grey.shade300 : Brand.goldSoft,
      borderRadius: BorderRadius.circular(10),
    ),
    child: FittedBox(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${date.day}',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          Text(
            '${_months[date.month - 1]} ${date.year % 100}',
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    ),
  );
}
