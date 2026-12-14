import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers.dart';
import 'common.dart';
import 'set_editor_page.dart';

/// Subjects and topics of one exam, with their question sets.
class ExamPage extends ConsumerWidget {
  const ExamPage({super.key, required this.exam});
  final Exam exam;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subjects = ref.watch(subjectsProvider(exam.id));
    return Scaffold(
      appBar: AppBar(title: Text('${exam.name.resolve('en')} · subjects')),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('subjects.new'),
        onPressed: () =>
            _editSubject(context, ref, null, subjects.value ?? const []),
        icon: const Icon(Icons.add),
        label: const Text('New subject'),
      ),
      body: switch (subjects) {
        AsyncData(:final value) when value.isEmpty => const Center(
          child: Text('No subjects yet.'),
        ),
        AsyncData(:final value) => ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            for (final s in value) _subjectTile(context, ref, s, value),
          ],
        ),
        AsyncError(:final error) => Center(
          child: Text('Could not load: $error'),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _subjectTile(
    BuildContext context,
    WidgetRef ref,
    Subject s,
    List<Subject> all,
  ) {
    final repo = ref.read(adminRepositoryProvider);
    return ExpansionTile(
      key: Key('subject.${s.id}'),
      initiallyExpanded: true,
      title: Text('${s.name.resolve('en')}  (${s.id}, order ${s.order})'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Edit subject',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _editSubject(context, ref, s, all),
          ),
          IconButton(
            tooltip: 'Add topic',
            key: Key('subject.${s.id}.addTopic'),
            icon: const Icon(Icons.playlist_add),
            onPressed: () => _editTopic(context, ref, s, null),
          ),
          IconButton(
            tooltip: 'Delete subject',
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              if (!await confirm(
                context,
                'Delete subject?',
                s.name.resolve('en'),
              )) {
                return;
              }
              try {
                await repo.deleteSubject(exam.id, s);
              } catch (e) {
                if (context.mounted) showMessage(context, '$e', error: true);
              }
            },
          ),
        ],
      ),
      children: [
        if (s.topics.isEmpty)
          const ListTile(title: Text('No topics. Use "Add topic".')),
        for (final t in s.topics)
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: ExpansionTile(
              key: Key('topic.${t.id}'),
              initiallyExpanded: true,
              title: Text('${t.name.resolve('en')}  (${t.id})'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Rename topic',
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () => _editTopic(context, ref, s, t),
                  ),
                  IconButton(
                    tooltip: 'Delete topic',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: t.sets.isNotEmpty
                        ? null
                        : () => repo.saveSubject(
                            exam.id,
                            s.copyWith(
                              topics: [
                                for (final x in s.topics)
                                  if (x.id != t.id) x,
                              ],
                            ),
                          ),
                  ),
                  FilledButton.tonal(
                    key: Key('topic.${t.id}.newSet'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SetEditorPage(
                          examId: exam.id,
                          subject: s,
                          topicId: t.id,
                        ),
                      ),
                    ),
                    child: const Text('New set'),
                  ),
                ],
              ),
              children: [
                for (final set in t.sets)
                  ListTile(
                    key: Key('set.${set.id}'),
                    contentPadding: const EdgeInsets.only(left: 48, right: 16),
                    leading: Icon(
                      set.premium
                          ? Icons.workspace_premium
                          : Icons.quiz_outlined,
                    ),
                    title: Text(set.title.resolve('en')),
                    subtitle: Text(
                      '${set.id} · ${set.questionCount} questions',
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => SetEditorPage(
                          examId: exam.id,
                          subject: s,
                          topicId: t.id,
                          setId: set.id,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _editSubject(
    BuildContext context,
    WidgetRef ref,
    Subject? s,
    List<Subject> all,
  ) => showDialog<void>(
    context: context,
    builder: (_) => _NamedItemDialog(
      title: s == null ? 'New subject' : 'Edit subject',
      id: s?.id,
      name: s?.name,
      order: s?.order ?? (all.isEmpty ? 1 : all.last.order + 1),
      takenIds: {for (final x in all) x.id},
      onSave: (id, name, order) => ref
          .read(adminRepositoryProvider)
          .saveSubject(
            exam.id,
            s?.copyWith(name: name, order: order) ??
                Subject(id: id, name: name, order: order!, topics: const []),
          ),
    ),
  );

  Future<void> _editTopic(
    BuildContext context,
    WidgetRef ref,
    Subject s,
    Topic? t,
  ) => showDialog<void>(
    context: context,
    builder: (_) => _NamedItemDialog(
      title: t == null ? 'New topic' : 'Rename topic',
      id: t?.id,
      name: t?.name,
      takenIds: {for (final x in s.topics) x.id},
      onSave: (id, name, _) => ref
          .read(adminRepositoryProvider)
          .saveSubject(
            exam.id,
            s.copyWith(
              topics: t == null
                  ? [...s.topics, Topic(id: id, name: name, sets: const [])]
                  : [
                      for (final x in s.topics)
                        x.id == t.id ? x.copyWith(name: name) : x,
                    ],
            ),
          ),
    ),
  );
}

/// Id + English/Odia name (+ optional order) dialog for subjects and topics.
class _NamedItemDialog extends StatefulWidget {
  const _NamedItemDialog({
    required this.title,
    required this.takenIds,
    required this.onSave,
    this.id,
    this.name,
    this.order,
  });

  final String title;
  final String? id;
  final LocalizedText? name;
  final int? order;
  final Set<String> takenIds;
  final Future<void> Function(String id, LocalizedText name, int? order) onSave;

  @override
  State<_NamedItemDialog> createState() => _NamedItemDialogState();
}

class _NamedItemDialogState extends State<_NamedItemDialog> {
  final _form = GlobalKey<FormState>();
  late final _id = TextEditingController(text: widget.id ?? '');
  late final _name = LocalizedControllers(widget.name);
  late final _order = TextEditingController(text: '${widget.order ?? ''}');
  bool _busy = false;

  @override
  void dispose() {
    _id.dispose();
    _name.dispose();
    _order.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await widget.onSave(
        widget.id ?? _id.text.trim(),
        _name.value,
        widget.order == null ? null : int.parse(_order.text.trim()),
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showMessage(context, 'Save failed: $e', error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.title),
    content: SizedBox(
      width: 420,
      child: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('item.id'),
              controller: _id,
              enabled: widget.id == null,
              decoration: const InputDecoration(labelText: 'Id (permanent)'),
              validator: widget.id == null
                  ? (v) => validateNewId(v, widget.takenIds)
                  : null,
            ),
            ..._name.fields('Name', keyPrefix: 'item.name'),
            if (widget.order != null)
              TextFormField(
                controller: _order,
                decoration: const InputDecoration(labelText: 'Order'),
                validator: (v) => int.tryParse(v?.trim() ?? '') == null
                    ? 'Whole number'
                    : null,
              ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        key: const Key('item.save'),
        onPressed: _busy ? null : _save,
        child: const Text('Save'),
      ),
    ],
  );
}
