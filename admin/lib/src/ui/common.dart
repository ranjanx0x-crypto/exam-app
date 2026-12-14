import 'package:exam_core/exam_core.dart';
import 'package:material_ui/material_ui.dart';

/// Content languages (owner decision: English + Odia).
const contentLanguages = {'en': 'English', 'or': 'Odia (ଓଡ଼ିଆ)'};

String categoryName(ExamCategory c) => switch (c) {
  ExamCategory.odishaState => 'Odisha state exams',
  ExamCategory.centralGovt => 'Central government jobs',
  ExamCategory.entrance => 'Entrance exams',
  ExamCategory.schoolBoard => 'School boards',
  ExamCategory.other => 'Other',
};

/// English + Odia text fields for one [LocalizedText].
class LocalizedControllers {
  LocalizedControllers([LocalizedText? initial])
    : en = TextEditingController(text: initial?.values['en'] ?? ''),
      or = TextEditingController(text: initial?.values['or'] ?? '');

  final TextEditingController en;
  final TextEditingController or;

  LocalizedText get value => LocalizedText({'en': en.text, 'or': or.text});

  void dispose() {
    en.dispose();
    or.dispose();
  }

  List<Widget> fields(
    String label, {
    bool requireEnglish = true,
    String keyPrefix = '',
  }) => [
    TextFormField(
      key: Key('$keyPrefix.en'),
      controller: en,
      decoration: InputDecoration(labelText: '$label (English)'),
      validator: (v) => requireEnglish && (v == null || v.trim().isEmpty)
          ? 'English is required'
          : null,
    ),
    TextFormField(
      key: Key('$keyPrefix.or'),
      controller: or,
      decoration: InputDecoration(labelText: '$label (Odia, optional)'),
    ),
  ];
}

String? validateNewId(String? v, Set<String> taken) {
  final id = v?.trim() ?? '';
  if (!isValidId(id)) {
    return 'Lowercase letters, digits, - or _, max 64 (e.g. ossc-cgl)';
  }
  if (taken.contains(id)) return 'This id is already used';
  return null;
}

Future<bool> confirm(BuildContext context, String title, String body) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            key: const Key('confirm.ok'),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    ) ??
    false;

void showMessage(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(text),
      backgroundColor: error ? Theme.of(context).colorScheme.error : null,
    ),
  );
}
