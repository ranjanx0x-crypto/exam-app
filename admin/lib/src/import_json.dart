import 'dart:convert';

import 'package:exam_core/exam_core.dart';

/// Result of parsing pasted question JSON.
class ImportResult {
  const ImportResult(this.questions, this.errors);
  final List<Question> questions;
  final List<String> errors;
  bool get ok => errors.isEmpty && questions.isNotEmpty;
}

/// Parses a JSON array of questions (or `{ "questions": [...] }`), the same
/// shape the AI pipeline will produce:
///
/// `[{"id": "q1", "text": "...", "options": ["A","B","C","D"],
///    "correctIndex": 0, "explanation": "..."}]`
///
/// Missing ids are generated from [idPrefix]. Every question is validated with
/// the same rules the app uses; nothing invalid is returned.
ImportResult parseQuestionsJson(String source, {String idPrefix = 'q'}) {
  Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException catch (e) {
    return ImportResult(const [], ['Not valid JSON: ${e.message}']);
  }
  final raw = switch (decoded) {
    List l => l,
    Map m when m['questions'] is List => m['questions'] as List,
    _ => null,
  };
  if (raw == null) {
    return const ImportResult([], ['Expected a JSON array of questions']);
  }
  final questions = <Question>[];
  final errors = <String>[];
  final ids = <String>{};
  for (var i = 0; i < raw.length; i++) {
    final item = raw[i];
    if (item is! Map) {
      errors.add('Item ${i + 1}: not an object');
      continue;
    }
    final m = item.cast<String, Object?>();
    final id = (m['id'] is String && (m['id'] as String).isNotEmpty)
        ? m['id'] as String
        : '$idPrefix${i + 1}';
    try {
      final q = Question.fromMap({...m, 'id': id}, 'import');
      if (!ids.add(q.id)) {
        errors.add('Item ${i + 1}: duplicate id "$id"');
        continue;
      }
      questions.add(q);
    } on FormatException catch (e) {
      errors.add('Item ${i + 1}: ${e.message}');
    }
  }
  if (raw.isEmpty) errors.add('No questions found');
  return ImportResult(questions, errors);
}
