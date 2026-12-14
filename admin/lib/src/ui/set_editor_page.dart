import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../import_json.dart';
import '../providers.dart';
import 'common.dart';

/// Editable question (strings kept as typed until save).
class QuestionDraft {
  QuestionDraft({
    required this.id,
    String text = '',
    List<String>? options,
    this.correctIndex = 0,
    String explanation = '',
  }) : text = TextEditingController(text: text),
       explanation = TextEditingController(text: explanation),
       options = [
         for (final o in options ?? const ['', '', '', ''])
           TextEditingController(text: o),
       ];

  factory QuestionDraft.from(Question q) => QuestionDraft(
    id: q.id,
    text: q.text,
    options: q.options,
    correctIndex: q.correctIndex,
    explanation: q.explanation,
  );

  final String id;
  final TextEditingController text;
  final TextEditingController explanation;
  final List<TextEditingController> options;
  int correctIndex;

  /// Validated question; throws FormatException with the reason.
  Question build() => Question.fromMap({
    'id': id,
    'text': text.text,
    'options': [for (final o in options) o.text],
    'correctIndex': correctIndex,
    'explanation': explanation.text,
  }, 'question');

  void dispose() {
    text.dispose();
    explanation.dispose();
    for (final o in options) {
      o.dispose();
    }
  }
}

class SetEditorPage extends ConsumerStatefulWidget {
  const SetEditorPage({
    super.key,
    required this.examId,
    required this.subject,
    required this.topicId,
    this.setId,
  });

  final String examId;
  final Subject subject;
  final String topicId;

  /// null = new set.
  final String? setId;

  @override
  ConsumerState<SetEditorPage> createState() => _SetEditorPageState();
}

class _SetEditorPageState extends ConsumerState<SetEditorPage> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _title = LocalizedControllers();
  String _language = 'en';
  bool _premium = false;
  bool _published = false;
  int _version = 0;
  final _questions = <QuestionDraft>[];
  bool _loading = true;
  bool _busy = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.setId == null) {
      _questions.add(QuestionDraft(id: 'q1'));
      setState(() => _loading = false);
      return;
    }
    try {
      final s = await ref.read(adminRepositoryProvider).getSet(widget.setId!);
      if (s == null) throw StateError('Set not found');
      _id.text = s.id;
      _title.en.text = s.title.values['en'] ?? '';
      _title.or.text = s.title.values['or'] ?? '';
      _language = s.language;
      _premium = s.premium;
      _published = s.published;
      _version = s.version;
      _questions.addAll(s.questions.map(QuestionDraft.from));
    } catch (e) {
      _loadError = '$e';
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  void dispose() {
    _id.dispose();
    _title.dispose();
    for (final q in _questions) {
      q.dispose();
    }
    super.dispose();
  }

  String _nextQuestionId() {
    final used = {for (final q in _questions) q.id};
    var n = _questions.length + 1;
    while (used.contains('q$n')) {
      n++;
    }
    return 'q$n';
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = ref.read(adminRepositoryProvider);
    final id = widget.setId ?? _id.text.trim();
    final List<Question> built;
    try {
      built = [
        for (var i = 0; i < _questions.length; i++)
          _withIndex(i, () => _questions[i].build()),
      ];
      if (built.isEmpty) {
        throw const FormatException('Add at least one question');
      }
    } on FormatException catch (e) {
      showMessage(context, e.message, error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      if (widget.setId == null && await repo.setExists(id)) {
        throw StateError('Set id "$id" is already used');
      }
      final saved = await repo.saveSet(
        QuestionSet(
          id: id,
          examId: widget.examId,
          subjectId: widget.subject.id,
          topicId: widget.topicId,
          title: _title.value,
          language: _language,
          version: _version,
          premium: _premium,
          published: _published,
          questions: built,
        ),
        widget.subject,
      );
      if (!mounted) return;
      showMessage(
        context,
        'Saved (version ${saved.version}, ${built.length} questions)',
      );
      Navigator.pop(context);
    } catch (e) {
      if (mounted) showMessage(context, 'Save failed: $e', error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static Question _withIndex(int i, Question Function() f) {
    try {
      return f();
    } on FormatException catch (e) {
      throw FormatException(
        'Question ${i + 1}: ${e.message.replaceFirst(RegExp(r'^question\S* '), '')}',
      );
    }
  }

  Future<void> _delete() async {
    if (!await confirm(
      context,
      'Delete this set?',
      'Students lose access immediately.',
    )) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(adminRepositoryProvider)
          .deleteSet(widget.setId!, widget.subject, widget.examId);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showMessage(context, 'Delete failed: $e', error: true);
      }
    }
  }

  Future<void> _import() async {
    final ctrl = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Import questions (JSON)'),
        content: SizedBox(
          width: 640,
          child: TextField(
            key: const Key('import.text'),
            controller: ctrl,
            maxLines: 16,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              hintText: '[{"text": "...", "options": ["A","B","C","D"], "correctIndex": 0, "explanation": "..."}]',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('import.ok'),
            onPressed: () => Navigator.pop(c, ctrl.text),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (text == null || !mounted) return;
    final used = {for (final q in _questions) q.id};
    final result = parseQuestionsJson(
      text,
      idPrefix: 'imp${DateTime.now().millisecondsSinceEpoch % 100000}_',
    );
    final fresh = [
      for (final q in result.questions)
        if (!used.contains(q.id)) q,
    ];
    setState(() {
      // Replace an untouched empty starter question.
      if (_questions.length == 1 && _questions.first.text.text.isEmpty) {
        _questions.removeAt(0).dispose();
      }
      _questions.addAll(fresh.map(QuestionDraft.from));
    });
    final skipped = result.questions.length - fresh.length;
    showMessage(
      context,
      'Imported ${fresh.length} question(s)'
      '${skipped > 0 ? ', $skipped skipped (id already in set)' : ''}'
      '${result.errors.isEmpty ? '' : '. Rejected: ${result.errors.join('; ')}'}',
      error: result.errors.isNotEmpty,
    );
  }

  @override
  Widget build(BuildContext context) {
    final topic = widget.subject.topics.firstWhere(
      (t) => t.id == widget.topicId,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.setId == null
              ? 'New set · ${topic.name.resolve('en')}'
              : 'Edit set (v$_version)',
        ),
        actions: [
          if (widget.setId != null)
            IconButton(
              tooltip: 'Delete set',
              onPressed: _busy ? null : _delete,
              icon: const Icon(Icons.delete_outline),
            ),
          TextButton.icon(
            onPressed: _busy || _loading ? null : _import,
            icon: const Icon(Icons.upload_file),
            label: const Text('Import JSON'),
          ),
          const SizedBox(width: 8),
          FilledButton(
            key: const Key('set.save'),
            onPressed: _busy || _loading ? null : _save,
            child: const Text('Save'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? Center(child: Text('Could not load set: $_loadError'))
          : Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    key: const Key('set.id'),
                    controller: _id,
                    enabled: widget.setId == null,
                    decoration: const InputDecoration(
                      labelText: 'Set id (permanent)',
                    ),
                    validator: widget.setId == null
                        ? (v) => validateNewId(v, const {})
                        : null,
                  ),
                  ..._title.fields('Title', keyPrefix: 'set.title'),
                  Wrap(
                    spacing: 24,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      DropdownButton<String>(
                        value: _language,
                        items: [
                          for (final e in contentLanguages.entries)
                            DropdownMenuItem(
                              value: e.key,
                              child: Text('Questions in ${e.value}'),
                            ),
                        ],
                        onChanged: (v) => setState(() => _language = v ?? 'en'),
                      ),
                      FilterChip(
                        label: const Text('Premium'),
                        selected: _premium,
                        onSelected: (v) => setState(() => _premium = v),
                      ),
                      FilterChip(
                        key: const Key('set.published'),
                        label: const Text('Published'),
                        selected: _published,
                        onSelected: (v) => setState(() => _published = v),
                      ),
                    ],
                  ),
                  const Divider(height: 32),
                  for (var i = 0; i < _questions.length; i++) _questionCard(i),
                  OutlinedButton.icon(
                    key: const Key('set.addQuestion'),
                    onPressed: () => setState(
                      () =>
                          _questions.add(QuestionDraft(id: _nextQuestionId())),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Add question'),
                  ),
                  const SizedBox(height: 48),
                ],
              ),
            ),
    );
  }

  Widget _questionCard(int i) {
    final q = _questions[i];
    return Card(
      key: Key('q.$i'),
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Question ${i + 1}  (${q.id})',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Remove question',
                  icon: const Icon(Icons.close),
                  onPressed: () =>
                      setState(() => _questions.removeAt(i).dispose()),
                ),
              ],
            ),
            TextField(
              key: Key('q.$i.text'),
              controller: q.text,
              maxLines: null,
              decoration: const InputDecoration(labelText: 'Question text'),
            ),
            RadioGroup<int>(
              groupValue: q.correctIndex,
              onChanged: (v) => setState(() => q.correctIndex = v ?? 0),
              child: Column(
                children: [
                  for (var o = 0; o < q.options.length; o++)
                    Row(
                      children: [
                        Radio<int>(key: Key('q.$i.correct.$o'), value: o),
                        Expanded(
                          child: TextField(
                            key: Key('q.$i.opt.$o'),
                            controller: q.options[o],
                            decoration: InputDecoration(
                              labelText:
                                  'Option ${String.fromCharCode(65 + o)}',
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Remove option',
                          icon: const Icon(Icons.remove_circle_outline),
                          onPressed: q.options.length <= 2
                              ? null
                              : () => setState(() {
                                  q.options.removeAt(o).dispose();
                                  if (q.correctIndex >= q.options.length) {
                                    q.correctIndex = 0;
                                  }
                                }),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            if (q.options.length < 6)
              TextButton(
                onPressed: () =>
                    setState(() => q.options.add(TextEditingController())),
                child: const Text('Add option'),
              ),
            TextField(
              controller: q.explanation,
              maxLines: null,
              decoration: const InputDecoration(
                labelText: 'Explanation (shown after answering)',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
