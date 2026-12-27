import 'dart:async';

import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../content/content_providers.dart';
import '../study/study_providers.dart';
import 'speaker.dart';

/// Free sets of a topic in the app language (all free sets if none is).
List<SetSummary> freeSets(Topic t, String lang) => [
  for (final s in setsFor(t, lang))
    if (!s.premium) s,
];

/// Sets of a topic in the app language; sets that carry no language in
/// their id are always included.
List<SetSummary> setsFor(Topic t, String lang) {
  final other = lang == 'or' ? '--en-' : '--or-';
  final own = [
    for (final s in t.sets)
      if (!s.id.contains(other)) s,
  ];
  return own.isEmpty ? t.sets : own;
}

enum _Note { none, loadFailed, nothing, noVoice, done }

/// Plays lessons (and questions) of an exam one topic after another.
class ListenScreen extends ConsumerStatefulWidget {
  const ListenScreen({super.key, required this.examId, this.topicId});
  final String examId;

  /// Topic to start with; the first one when null.
  final String? topicId;

  @override
  ConsumerState<ListenScreen> createState() => _ListenScreenState();
}

class _ListenScreenState extends ConsumerState<ListenScreen> {
  int? _index;
  bool _questions = true;
  bool _playing = false;
  bool _loading = false;
  double _speed = 1;
  _Note _note = _Note.none;
  String _line = '';

  List<(String, SpeechChunk)>? _chunks;
  int _at = 0;

  /// Every start/stop gets a new number; older loops see it and end.
  int _run = 0;
  late final Speaker _speaker = ref.read(speakerProvider);

  @override
  void dispose() {
    _run++;
    unawaited(_speaker.stop().catchError((_) {}));
    unawaited(_speaker.keepAwake(false).catchError((_) {}));
    super.dispose();
  }

  Future<List<(String, SpeechChunk)>> _load(
    Subject s,
    Topic t,
    String lang,
  ) async {
    final note = await ref
        .read(studyRepositoryProvider)
        .getNote(widget.examId, s.id, t.id);
    final out = <(String, SpeechChunk)>[];
    if (note != null) {
      final l = note.body.values.containsKey(lang) ? lang : 'en';
      out.add((l, SpeechChunk(t.name.resolve(l), pauseSeconds: 1)));
      out.addAll(lessonSpeech(note.body.resolve(l)).map((c) => (l, c)));
      for (final chapter in note.chapters.skip(1)) {
        final more = await ref
            .read(studyRepositoryProvider)
            .getNote(widget.examId, s.id, chapter.topicId);
        if (more == null) continue;
        out.add((l, SpeechChunk(chapter.title.resolve(l), pauseSeconds: 1)));
        out.addAll(lessonSpeech(more.body.resolve(l)).map((c) => (l, c)));
      }
    }
    if (_questions) {
      final repo = ref.read(contentRepositoryProvider);
      var n = 1;
      for (final summary in freeSets(t, lang)) {
        final set = await repo.getQuestionSet(summary.id);
        for (final q in set.questions) {
          out.addAll(
            questionSpeech(
              q,
              number: n++,
              language: set.language,
            ).map((c) => (set.language, c)),
          );
        }
      }
    }
    return out;
  }

  Future<void> _play(List<(Subject, Topic)> all) async {
    final lang = Localizations.localeOf(context).languageCode;
    final run = ++_run;
    bool live() => mounted && run == _run;
    setState(() {
      _playing = true;
      _note = _Note.none;
    });
    try {
      await _speaker.keepAwake(true);
      await _speaker.setSpeed(_speed);
      String? voice;
      while (live()) {
        if (_chunks == null) {
          setState(() => _loading = true);
          final (s, t) = all[_index!];
          final loaded = await _load(s, t, lang);
          if (!live()) return;
          setState(() {
            _loading = false;
            _chunks = loaded;
            _at = 0;
          });
        }
        final chunks = _chunks!;
        if (chunks.isEmpty && _index == all.length - 1) {
          return _halt(_Note.nothing);
        }
        while (live() && _at < chunks.length) {
          final (l, c) = chunks[_at];
          if (l != voice) {
            final ok = await _speaker.setLanguage(l);
            if (!live()) return;
            if (!ok) return _halt(_Note.noVoice);
            voice = l;
          }
          setState(() => _line = c.text);
          await _speaker.speak(c.text);
          if (!live()) return;
          if (c.pauseSeconds > 0) {
            await Future<void>.delayed(Duration(seconds: c.pauseSeconds));
            if (!live()) return;
          }
          _at++;
        }
        if (!live()) return;
        if (_index! + 1 >= all.length) {
          _at = 0;
          return _halt(_Note.done);
        }
        setState(() {
          _index = _index! + 1;
          _chunks = null;
        });
      }
    } catch (_) {
      if (live()) _halt(_Note.loadFailed);
    }
  }

  void _halt(_Note note) {
    _run++;
    unawaited(_speaker.stop().catchError((_) {}));
    unawaited(_speaker.keepAwake(false).catchError((_) {}));
    setState(() {
      _playing = false;
      _loading = false;
      _note = note;
    });
  }

  void _moveTo(List<(Subject, Topic)> all, int i) {
    final wasPlaying = _playing;
    _halt(_Note.none);
    setState(() {
      _index = i;
      _chunks = null;
      _line = '';
    });
    if (wasPlaying) _play(all);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final text = Theme.of(context).textTheme;
    final subjects = ref.watch(subjectsProvider(widget.examId));
    final all = [
      for (final s in subjects.value ?? const <Subject>[])
        for (final t in s.topics) (s, t),
    ];
    if (all.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.listen)),
        body: Center(
          child: subjects.isLoading
              ? const CircularProgressIndicator()
              : Text(subjects.hasError ? l10n.loadFailed : l10n.examNoSubjects),
        ),
      );
    }
    if (_index == null) {
      final i = all.indexWhere((x) => x.$2.id == widget.topicId);
      _index = i < 0 ? 0 : i;
    }
    final i = _index!;
    final (s, t) = all[i];
    final message = switch (_note) {
      _Note.none => null,
      _Note.loadFailed => l10n.loadFailed,
      _Note.nothing => l10n.listenNothing,
      _Note.noVoice => l10n.listenNoVoice,
      _Note.done => l10n.listenDone,
    };
    return Scaffold(
      appBar: AppBar(title: Text(l10n.listen)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            s.name.resolve(lang),
            textAlign: TextAlign.center,
            style: text.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(
            t.name.resolve(lang),
            key: const Key('listen.topic'),
            textAlign: TextAlign.center,
            style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            '${i + 1} / ${all.length}',
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                key: const Key('listen.previous'),
                tooltip: l10n.listenPrevious,
                iconSize: 52,
                onPressed: i == 0 ? null : () => _moveTo(all, i - 1),
                icon: const Icon(Icons.skip_previous_rounded),
              ),
              const SizedBox(width: 12),
              IconButton.filled(
                key: const Key('listen.play'),
                tooltip: _playing ? l10n.listenPause : l10n.listenPlay,
                iconSize: 84,
                style: IconButton.styleFrom(
                  backgroundColor: Brand.blue,
                  foregroundColor: Colors.white,
                ),
                onPressed: _playing
                    ? () => _halt(_Note.none)
                    : () => _play(all),
                icon: Icon(
                  _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                key: const Key('listen.next'),
                tooltip: l10n.listenNext,
                iconSize: 52,
                onPressed: i == all.length - 1
                    ? null
                    : () => _moveTo(all, i + 1),
                icon: const Icon(Icons.skip_next_rounded),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading) const LinearProgressIndicator(),
          if (message != null)
            Text(
              message,
              key: const Key('listen.message'),
              textAlign: TextAlign.center,
              style: text.bodyLarge,
            )
          else
            Text(
              _line,
              key: const Key('listen.line'),
              textAlign: TextAlign.center,
              style: text.titleMedium,
            ),
          const SizedBox(height: 24),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l10n.listenLessons)),
              ButtonSegment(value: true, label: Text(l10n.listenBoth)),
            ],
            selected: {_questions},
            onSelectionChanged: (v) {
              _questions = v.first;
              _moveTo(all, i);
            },
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(l10n.listenSpeed),
              Expanded(
                child: Slider(
                  value: _speed,
                  min: .5,
                  max: 1.5,
                  divisions: 4,
                  label: '${_speed}x',
                  onChanged: (v) {
                    setState(() => _speed = v);
                    unawaited(_speaker.setSpeed(v).catchError((_) {}));
                  },
                ),
              ),
              Text('${_speed}x'),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            l10n.listenKeepOpen,
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}
