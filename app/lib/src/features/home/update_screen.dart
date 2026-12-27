import 'package:exam_core/exam_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../pdf/pdf_screen.dart';

String eventTypeLabel(AppLocalizations l10n, ExamEventType t) => switch (t) {
  ExamEventType.notification => l10n.evNotification,
  ExamEventType.lastDate => l10n.evLastDate,
  ExamEventType.exam => l10n.evExam,
  ExamEventType.admitCard => l10n.evAdmitCard,
  ExamEventType.result => l10n.evResult,
};

String eventWhen(AppLocalizations l10n, int days) => days == 0
    ? l10n.evToday
    : days > 0
    ? l10n.evInDays(days)
    : l10n.evDaysAgo(-days);

/// One update: what it says, the official PDF in the app, then Apply.
class UpdateScreen extends StatelessWidget {
  const UpdateScreen({super.key, required this.event, required this.today});
  final ExamEvent event;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    final e = event;
    final title = e.title.resolve(lang);
    final source = Uri.parse(e.sourceUrl);
    final pdf =
        e.pdfUrl ??
        (source.path.toLowerCase().endsWith('.pdf') ? e.sourceUrl : null);
    final d = e.date;
    return Scaffold(
      appBar: AppBar(title: Text(eventTypeLabel(l10n, e.type))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(e.examName.resolve(lang), style: text.bodyMedium),
          const SizedBox(height: 4),
          Text(
            title,
            key: const Key('update.title'),
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Card(
            color: Brand.goldSoft,
            child: ListTile(
              leading: const Icon(Icons.event_rounded, color: Brand.onGold),
              title: Text(
                MaterialLocalizations.of(context).formatFullDate(d),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Brand.onGold,
                ),
              ),
              subtitle: Text(
                eventWhen(l10n, e.daysFrom(today)),
                style: const TextStyle(color: Brand.onGold),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.evBrief,
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            e.brief?.resolve(lang) ?? l10n.evNoBrief,
            key: const Key('update.brief'),
            style: text.bodyLarge,
          ),
          const SizedBox(height: 20),
          if (pdf == null)
            Text(l10n.evNoPdf, style: text.bodySmall)
          else
            FilledButton.icon(
              key: const Key('update.pdf'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () => openPdf(context, url: pdf, title: title),
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: Text(l10n.evReadPdf),
            ),
          const SizedBox(height: 10),
          if (e.applyUrl case final apply?)
            FilledButton.icon(
              key: const Key('update.apply'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                backgroundColor: Brand.gold,
                foregroundColor: Brand.onGold,
              ),
              onPressed: () => openWebsite(context, apply),
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(l10n.evApply),
            )
          else
            TextButton.icon(
              key: const Key('update.site'),
              onPressed: () => openWebsite(context, e.sourceUrl),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: Text(l10n.evOfficialSite),
            ),
        ],
      ),
    );
  }
}
