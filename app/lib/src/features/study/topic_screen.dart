import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_providers.dart';
import '../content/content_providers.dart';
import '../content/set_card.dart';
import '../listen/listen_screen.dart' show freeSets, setsFor;
import 'markdown_view.dart';
import 'study_providers.dart';

/// One plan step: study notes for a topic, then its topic test.
class TopicScreen extends ConsumerStatefulWidget {
  const TopicScreen({
    super.key,
    required this.examId,
    required this.subjectId,
    required this.topicId,
  });

  final String examId;
  final String subjectId;
  final String topicId;

  @override
  ConsumerState<TopicScreen> createState() => _TopicScreenState();
}

class _TopicScreenState extends ConsumerState<TopicScreen> {
  bool _busy = false;
  int _page = 0;
  int _chapter = 0;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _goPage(int page) {
    setState(() => _page = page);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _goChapter(int chapter) {
    _chapter = chapter;
    _goPage(0);
  }

  TopicRef get _ref => (
    examId: widget.examId,
    subjectId: widget.subjectId,
    topicId: widget.topicId,
  );

  Future<void> _markRead(PlanTopic topic) async {
    final l10n = AppLocalizations.of(context);
    final uid = ref.read(authStateProvider).value?.uid;
    final profile = ref.read(userProfileProvider).value;
    if (uid == null || profile == null) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(studyRepositoryProvider)
          .markNotesRead(
            uid,
            topic,
            profile: profile,
            today: dayString(ref.read(clockProvider)()),
          );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.saveFailedRetry)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _toggleWeak(PlanTopic topic, bool weak) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final uid = ref.read(authStateProvider).value?.uid;
    if (uid == null) return;
    setState(() => _busy = true);
    try {
      await ref
          .read(studyRepositoryProvider)
          .setWeak(
            uid,
            examId: topic.examId,
            subjectId: topic.subject.id,
            topicId: topic.topic.id,
            weak: weak,
          );
      if (weak) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.markedWeakSnack)));
      }
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.saveFailedRetry)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final topic = ref.watch(planTopicProvider(_ref));
    final note = ref.watch(noteProvider(_ref));
    final chapters = note.value?.chapters ?? const <LessonChapter>[];
    final chapter = chapters.isEmpty
        ? 0
        : _chapter.clamp(0, chapters.length - 1);
    // The first chapter is the topic's own note; the others load when opened.
    final shown = chapter == 0
        ? note
        : ref.watch(
            noteProvider((
              examId: widget.examId,
              subjectId: widget.subjectId,
              topicId: chapters[chapter].topicId,
            )),
          );
    final exam = ref.watch(examProvider(widget.examId)).value;
    final text = Theme.of(context).textTheme;

    final t = topic.value;
    if (topic is AsyncData && t == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.topicNotFound)),
      );
    }
    if (t == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: topic.hasError
              ? Text(l10n.loadFailed)
              : const CircularProgressIndicator(),
        ),
      );
    }
    final set = freeSets(t.topic, lang).firstOrNull;
    final n = note.value;
    final minutes = shown.value?.readMinutes;
    final pages = lessonPages(shown.value?.body.resolve(lang) ?? '');
    final page = _page.clamp(0, pages.length - 1);

    return Scaffold(
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 168,
            actions: [
              IconButton(
                key: const Key('topic.weak'),
                tooltip: (t.progress?.markedWeak ?? false)
                    ? l10n.unmarkWeak
                    : l10n.markWeak,
                onPressed: _busy
                    ? null
                    : () => _toggleWeak(t, !(t.progress?.markedWeak ?? false)),
                icon: Icon(
                  (t.progress?.markedWeak ?? false)
                      ? Icons.flag_rounded
                      : Icons.outlined_flag_rounded,
                ),
              ),
              IconButton(
                key: const Key('topic.doubt'),
                tooltip: l10n.doubtTitle,
                onPressed: () => context.push(
                  AppRoutes.doubts(topic: t.topic.name.resolve(lang)),
                ),
                icon: const Icon(Icons.live_help_outlined),
              ),
            ],
            backgroundColor: Brand.blue,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsetsDirectional.only(
                start: 56,
                bottom: 14,
                end: 16,
              ),
              title: Text(
                t.topic.name.resolve(lang),
                key: const Key('topic.title'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Brand.blue, Brand.blueDeep],
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(56, 64, 16, 0),
                alignment: Alignment.topLeft,
                child: Text(
                  '${t.subject.name.resolve(lang)} · ${exam?.name.resolve(lang) ?? ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFFD5E0F7)),
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            sliver: SliverList.list(
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (minutes != null)
                      _Pill(
                        icon: Icons.schedule_rounded,
                        label: l10n.readMinutes(minutes),
                      ),
                    if (n != null)
                      _Pill(
                        icon: Icons.menu_book_rounded,
                        label: lessonLabel(l10n, t.topic),
                      ),
                    if (n?.aiGenerated ?? false)
                      _Pill(
                        icon: Icons.auto_awesome_rounded,
                        label: l10n.aiWritten,
                      ),
                    if (t.done)
                      _Pill(
                        icon: Icons.check_circle_rounded,
                        label: l10n.topicDone,
                        green: true,
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                if (n != null || set != null) ...[
                  FilledButton.icon(
                    key: const Key('topic.listen'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                      backgroundColor: Brand.gold,
                      foregroundColor: Brand.onGold,
                    ),
                    onPressed: () => context.push(
                      AppRoutes.listen(widget.examId, topicId: widget.topicId),
                    ),
                    icon: const Icon(Icons.headphones_rounded),
                    label: Text(l10n.listenLesson),
                  ),
                  const SizedBox(height: 14),
                ],
                if (chapters.length > 1) ...[
                  Card(
                    margin: EdgeInsets.zero,
                    clipBehavior: Clip.antiAlias,
                    child: ExpansionTile(
                      key: const Key('topic.chapters'),
                      title: Text(
                        l10n.chapterOf(chapter + 1, chapters.length),
                        style: text.bodySmall,
                      ),
                      subtitle: Text(
                        chapters[chapter].title.resolve(lang),
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      children: [
                        for (final (i, c) in chapters.indexed)
                          ListTile(
                            key: Key('topic.chapter.$i'),
                            selected: i == chapter,
                            leading: Text('${i + 1}'),
                            title: Text(c.title.resolve(lang)),
                            onTap: () => _goChapter(i),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
                switch (shown) {
                  AsyncData(value: StudyNote()) => LessonPagesView(
                    key: const Key('topic.notes'),
                    pages: pages,
                    page: page,
                    onPage: _goPage,
                    onNextChapter: chapter < chapters.length - 1
                        ? () => _goChapter(chapter + 1)
                        : null,
                  ),
                  AsyncData() => Card(
                    key: const Key('topic.noNotes'),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(l10n.notesMissing, style: text.bodyLarge),
                    ),
                  ),
                  AsyncError() => Text(l10n.loadFailed),
                  _ => const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                },
                if (t.topic.sets.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Text(
                    l10n.topicTests,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final (i, s) in setsFor(t.topic, lang).indexed)
                    SetCard(set: s, keyPrefix: 'topic.set', extra: i > 0),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              // While a lesson has more pages, going on is the main action;
              // "Mark as read" and the test come on its last page.
              if (page < pages.length - 1)
                Expanded(
                  child: FilledButton.icon(
                    key: const Key('topic.pageNext'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      textStyle: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    onPressed: () => _goPage(page + 1),
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(l10n.lessonNextOf(page + 2, pages.length)),
                  ),
                ),
              if (page == pages.length - 1 && n != null) ...[
                Expanded(
                  child: OutlinedButton.icon(
                    key: const Key('topic.markRead'),
                    onPressed: _busy || t.notesRead ? null : () => _markRead(t),
                    icon: Icon(
                      t.notesRead ? Icons.check_circle_rounded : Icons.check,
                    ),
                    label: Text(t.notesRead ? l10n.notesRead : l10n.markRead),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              if (page == pages.length - 1)
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    key: const Key('topic.test'),
                    onPressed: set == null
                        ? null
                        : () => context.push(AppRoutes.quiz(set.id)),
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: Text(
                      set == null ? l10n.noTestYet : l10n.takeTopicTest,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Full lesson · 10 pages" or "Short notes · full lesson coming".
String lessonLabel(AppLocalizations l10n, Topic t) =>
    t.hasFullLesson ? l10n.fullLesson(t.lessonPages) : l10n.shortNotes;

/// One page of a lesson with the list of all pages above it. The large Next
/// button is in the bar at the bottom of the screen.
class LessonPagesView extends StatelessWidget {
  const LessonPagesView({
    super.key,
    required this.pages,
    required this.page,
    required this.onPage,
    this.onNextChapter,
  });
  final List<LessonPage> pages;
  final int page;
  final ValueChanged<int> onPage;
  final VoidCallback? onNextChapter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final i = page.clamp(0, pages.length - 1);
    final p = pages[i];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (pages.length > 1) ...[
          Card(
            margin: EdgeInsets.zero,
            clipBehavior: Clip.antiAlias,
            child: ExpansionTile(
              // A new key per page closes the list after a choice.
              key: ValueKey('topic.contents.$i'),
              leading: const Icon(Icons.list_rounded),
              title: Text(
                l10n.lessonPageOf(i + 1, pages.length),
                key: const Key('topic.page'),
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(l10n.lessonContents),
              children: [
                for (final (k, x) in pages.indexed)
                  ListTile(
                    key: Key('topic.goPage.$k'),
                    dense: true,
                    selected: k == i,
                    leading: Text('${k + 1}'),
                    title: Text(
                      x.title ?? l10n.lessonPageOf(k + 1, pages.length),
                    ),
                    onTap: () => onPage(k),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: (i + 1) / pages.length),
          const SizedBox(height: 12),
        ],
        if (p.title != null) ...[
          Text(
            p.title!,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
        ],
        NotesMarkdown(p.body),
        if (i > 0) ...[
          const SizedBox(height: 12),
          OutlinedButton.icon(
            key: const Key('topic.pagePrevious'),
            onPressed: () => onPage(i - 1),
            icon: const Icon(Icons.arrow_back_rounded),
            label: Text(l10n.previous),
          ),
        ],
        if (onNextChapter != null && i == pages.length - 1) ...[
          const SizedBox(height: 10),
          FilledButton.icon(
            key: const Key('topic.nextChapter'),
            onPressed: onNextChapter,
            icon: const Icon(Icons.menu_book_rounded),
            label: Text(l10n.nextChapter),
          ),
        ],
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, this.green = false});
  final IconData icon;
  final String label;
  final bool green;

  @override
  Widget build(BuildContext context) {
    final bg = green ? const Color(0xFFE3F4EF) : Brand.goldSoft;
    final fg = green ? const Color(0xFF0F6B57) : Brand.onGold;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(color: fg, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
