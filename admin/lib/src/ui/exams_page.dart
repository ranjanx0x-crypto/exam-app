import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers.dart';
import 'common.dart';
import 'exam_page.dart';

class ExamsPage extends ConsumerWidget {
  const ExamsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final exams = ref.watch(examsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exams'),
        actions: [
          TextButton(
            onPressed: ref.read(adminAuthProvider).signOut,
            child: const Text('Sign out'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('exams.new'),
        onPressed: () =>
            showExamDialog(context, ref, existing: exams.value ?? const []),
        icon: const Icon(Icons.add),
        label: const Text('New exam'),
      ),
      body: switch (exams) {
        AsyncData(:final value) when value.isEmpty => const Center(
          child: Text('No exams yet. Create the first one.'),
        ),
        AsyncData(:final value) => ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            for (final e in value)
              ListTile(
                key: Key('exams.item.${e.id}'),
                title: Text(e.name.resolve('en')),
                subtitle: Text(
                  '${e.id} · ${categoryName(e.category)} · order ${e.order}',
                ),
                leading: Icon(
                  e.published ? Icons.public : Icons.edit_note,
                  color: e.published ? Colors.green : null,
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(e.published ? 'Published' : 'Draft'),
                    IconButton(
                      tooltip: 'Edit exam',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => showExamDialog(
                        context,
                        ref,
                        exam: e,
                        existing: value,
                      ),
                    ),
                  ],
                ),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => ExamPage(exam: e)),
                ),
              ),
          ],
        ),
        AsyncError(:final error) => Center(
          child: Text('Could not load exams: $error'),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

Future<void> showExamDialog(
  BuildContext context,
  WidgetRef ref, {
  Exam? exam,
  required List<Exam> existing,
}) => showDialog<void>(
  context: context,
  builder: (_) =>
      _ExamDialog(exam: exam, takenIds: {for (final e in existing) e.id}),
);

class _ExamDialog extends ConsumerStatefulWidget {
  const _ExamDialog({this.exam, required this.takenIds});
  final Exam? exam;
  final Set<String> takenIds;

  @override
  ConsumerState<_ExamDialog> createState() => _ExamDialogState();
}

class _ExamDialogState extends ConsumerState<_ExamDialog> {
  final _form = GlobalKey<FormState>();
  late final _id = TextEditingController(text: widget.exam?.id ?? '');
  late final _name = LocalizedControllers(widget.exam?.name);
  late final _desc = LocalizedControllers(widget.exam?.description);
  late final _order = TextEditingController(text: '${widget.exam?.order ?? 0}');
  late ExamCategory _category =
      widget.exam?.category ?? ExamCategory.odishaState;
  late bool _published = widget.exam?.published ?? false;
  bool _busy = false;

  @override
  void dispose() {
    _id.dispose();
    _name.dispose();
    _desc.dispose();
    _order.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final exam = Exam(
      id: widget.exam?.id ?? _id.text.trim(),
      name: _name.value,
      description: _desc.value,
      order: int.parse(_order.text.trim()),
      category: _category,
      published: _published,
    );
    try {
      await ref.read(adminRepositoryProvider).saveExam(exam);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showMessage(context, 'Save failed: $e', error: true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final creating = widget.exam == null;
    return AlertDialog(
      title: Text(creating ? 'New exam' : 'Edit exam'),
      content: SizedBox(
        width: 480,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  key: const Key('exam.id'),
                  controller: _id,
                  enabled: creating,
                  decoration: const InputDecoration(
                    labelText: 'Id (permanent)',
                  ),
                  validator: creating
                      ? (v) => validateNewId(v, widget.takenIds)
                      : null,
                ),
                ..._name.fields('Name', keyPrefix: 'exam.name'),
                ..._desc.fields(
                  'Description',
                  requireEnglish: false,
                  keyPrefix: 'exam.desc',
                ),
                DropdownButtonFormField<ExamCategory>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: [
                    for (final c in ExamCategory.values)
                      DropdownMenuItem(value: c, child: Text(categoryName(c))),
                  ],
                  onChanged: (c) => setState(() => _category = c ?? _category),
                ),
                TextFormField(
                  key: const Key('exam.order'),
                  controller: _order,
                  decoration: const InputDecoration(
                    labelText: 'Order (lower first)',
                  ),
                  validator: (v) => int.tryParse(v?.trim() ?? '') == null
                      ? 'Whole number'
                      : null,
                ),
                SwitchListTile(
                  key: const Key('exam.published'),
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Published (visible to students)'),
                  value: _published,
                  onChanged: (v) => setState(() => _published = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('exam.save'),
          onPressed: _busy ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
