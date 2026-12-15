/// "Ask a doubt" (users/{uid}/doubts/{id}): the student's question; an AI
/// answer is added by the daily content run. Human experts: later.
library;

enum DoubtStatus { open, answered }

class Doubt {
  const Doubt({
    required this.id,
    required this.text,
    required this.status,
    this.examId,
    this.topic,
    this.answer,
    this.createdAt,
  });

  factory Doubt.fromMap(String id, Map<String, Object?> m) {
    final answer = m['answer'];
    return Doubt(
      id: id,
      text: m['text'] is String ? m['text'] as String : '',
      examId: m['examId'] as String?,
      topic: m['topic'] as String?,
      answer: answer is String && answer.trim().isNotEmpty ? answer : null,
      status: m['status'] == 'answered' && answer is String
          ? DoubtStatus.answered
          : DoubtStatus.open,
      createdAt: m['createdAt'] is DateTime ? m['createdAt'] as DateTime : null,
    );
  }

  final String id;
  final String text;
  final DoubtStatus status;
  final String? examId;

  /// Free-text topic the student typed or the topic screen it came from.
  final String? topic;

  /// AI-written markdown answer.
  final String? answer;
  final DateTime? createdAt;

  static const maxLength = 1000;

  /// Trimmed text, or null if it is empty or too long.
  static String? clean(String raw) {
    final t = raw.trim();
    return t.length < 5 || t.length > maxLength ? null : t;
  }
}
