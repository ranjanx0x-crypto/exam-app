import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/brand.dart';
import '../../l10n/app_localizations.dart';
import '../content/content_providers.dart';
import '../study/topic_screen.dart' show LessonPagesView;

/// Current affairs, daily GK and the Odisha GK book. The first two are
/// filled every day by the daily run (content/PROMPT.md, "gkDaily").
class GkScreen extends ConsumerWidget {
  const GkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.gkTitle),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            tabs: [
              Tab(key: const Key('gk.tab.news'), text: l10n.gkNews),
              Tab(key: const Key('gk.tab.daily'), text: l10n.gkDaily),
              Tab(key: const Key('gk.tab.odisha'), text: l10n.gkOdisha),
            ],
          ),
        ),
        body: const TabBarView(children: [_NewsTab(), _DailyTab(), _BookTab()]),
      ),
    );
  }
}

String areaLabel(AppLocalizations l10n, NewsArea a) => switch (a) {
  NewsArea.odisha => l10n.areaOdisha,
  NewsArea.india => l10n.areaIndia,
  NewsArea.world => l10n.areaWorld,
  NewsArea.economy => l10n.areaEconomy,
  NewsArea.science => l10n.areaScience,
  NewsArea.sports => l10n.areaSports,
  NewsArea.awards => l10n.areaAwards,
};

/// Loading, error and empty states shared by the three tabs.
class _Loaded<T> extends StatelessWidget {
  const _Loaded({
    required this.value,
    required this.onRefresh,
    required this.builder,
  });
  final AsyncValue<List<T>> value;
  final Future<void> Function() onRefresh;
  final List<Widget> Function(List<T>) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: switch (value) {
          AsyncData(value: final v) when v.isNotEmpty => builder(v),
          AsyncData() || AsyncError() => [
            Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                value.hasError ? l10n.loadFailed : l10n.gkEmpty,
                key: const Key('gk.empty'),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          _ => const [
            Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            ),
          ],
        },
      ),
    );
  }
}

class _DayTitle extends StatelessWidget {
  const _DayTitle(this.date);
  final DateTime date;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12, bottom: 6),
    child: Text(
      MaterialLocalizations.of(context).formatMediumDate(date),
      style: Theme.of(context).textTheme.titleMedium
          ?.copyWith(fontWeight: FontWeight.w800),
    ),
  );
}

class _NewsTab extends ConsumerStatefulWidget {
  const _NewsTab();

  @override
  ConsumerState<_NewsTab> createState() => _NewsTabState();
}

class _NewsTabState extends ConsumerState<_NewsTab> {
  NewsArea? _area;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final all = ref.watch(gkDaysProvider);
    return _Loaded<GkDay>(
      value: all.whenData(
        (d) => [
          for (final x in d)
            if (x.news.isNotEmpty) x,
        ],
      ),
      onRefresh: () => ref.refresh(gkDaysProvider.future),
      builder: (days) => [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final a in [null, ...NewsArea.values])
              ChoiceChip(
                key: Key('gk.area.${a?.name ?? 'all'}'),
                label: Text(a == null ? l10n.filterAll : areaLabel(l10n, a)),
                selected: _area == a,
                showCheckmark: false,
                selectedColor: Brand.blue,
                labelStyle: TextStyle(
                  color: _area == a ? Colors.white : null,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) => setState(() => _area = a),
              ),
          ],
        ),
        for (final d in days)
          if (d.news.where((n) => _area == null || n.area == _area).toList()
              case final news when news.isNotEmpty) ...[
            _DayTitle(d.date),
            for (final n in news)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        areaLabel(l10n, n.area),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        n.title.resolve(lang),
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      Text(n.text.resolve(lang)),
                      const SizedBox(height: 6),
                      Text(
                        l10n.gkSource(n.source),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
          ],
      ],
    );
  }
}

class _DailyTab extends ConsumerWidget {
  const _DailyTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return _Loaded<GkDay>(
      value: ref
          .watch(gkDaysProvider)
          .whenData(
            (d) => [
              for (final x in d)
                if (x.facts.isNotEmpty || x.quizIds.isNotEmpty) x,
            ],
          ),
      onRefresh: () => ref.refresh(gkDaysProvider.future),
      builder: (days) => [
        for (final (i, d) in days.indexed) ...[
          _DayTitle(d.date),
          if (d.quizFor(lang) case final id?)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FilledButton.icon(
                key: Key('gk.quiz.$i'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                onPressed: () => context.push(AppRoutes.quiz(id)),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(l10n.gkQuiz),
              ),
            ),
          for (final f in d.facts)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.all(14),
                title: Text(
                  f.title.resolve(lang),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(f.text.resolve(lang)),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _BookTab extends ConsumerWidget {
  const _BookTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return _Loaded<GkChapter>(
      value: ref.watch(odishaGkProvider),
      onRefresh: () => ref.refresh(odishaGkProvider.future),
      builder: (chapters) => [
        Text(l10n.gkOdishaIntro),
        const SizedBox(height: 10),
        for (final (i, c) in chapters.indexed)
          Card(
            margin: const EdgeInsets.only(bottom: 8),
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              key: Key('gk.chapter.$i'),
              leading: TintIcon(Icons.menu_book_rounded, tint: i % 5, size: 44),
              title: Text(
                '${i + 1}. ${c.title.resolve(lang)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                l10n.fullLesson(lessonPages(c.body.resolve(lang)).length),
              ),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => GkChapterScreen(chapters, i),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Reads one chapter page by page, then goes on to the next chapter.
class GkChapterScreen extends StatefulWidget {
  const GkChapterScreen(this.chapters, this.start, {super.key});
  final List<GkChapter> chapters;
  final int start;

  @override
  State<GkChapterScreen> createState() => _GkChapterScreenState();
}

class _GkChapterScreenState extends State<GkChapterScreen> {
  late int _chapter = widget.start;
  int _page = 0;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _go(int chapter, int page) {
    setState(() {
      _chapter = chapter;
      _page = page;
    });
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final c = widget.chapters[_chapter];
    final pages = lessonPages(c.body.resolve(lang));
    final page = _page.clamp(0, pages.length - 1);
    return Scaffold(
      appBar: AppBar(title: Text(c.title.resolve(lang))),
      body: ListView(
        controller: _scroll,
        padding: const EdgeInsets.all(16),
        children: [
          LessonPagesView(
            pages: pages,
            page: page,
            onPage: (p) => _go(_chapter, p),
            onNextChapter: _chapter < widget.chapters.length - 1
                ? () => _go(_chapter + 1, 0)
                : null,
          ),
        ],
      ),
      bottomNavigationBar: page == pages.length - 1
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  key: const Key('gk.pageNext'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                  ),
                  onPressed: () => _go(_chapter, page + 1),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: Text(l10n.lessonNextOf(page + 2, pages.length)),
                ),
              ),
            ),
    );
  }
}
