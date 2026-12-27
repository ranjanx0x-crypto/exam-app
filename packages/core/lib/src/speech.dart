/// Turns lessons and questions into short plain-text pieces for the phone's
/// text-to-speech voice (listening while driving or walking).
library;

import 'models.dart';

/// Longest piece handed to the voice at once. Pause/resume repeats at most
/// one piece, so they are kept short.
const speechChunkLength = 280;

/// One spoken piece, then [pauseSeconds] of silence.
class SpeechChunk {
  const SpeechChunk(this.text, {this.pauseSeconds = 0});
  final String text;
  final int pauseSeconds;
}

String _plain(String s) => s
    .replaceAll(RegExp(r'\*+|`+'), '')
    .replaceAll(RegExp(r'_{2,}'), ' … ')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

/// Splits at sentence ends (English and Odia), then at spaces if a sentence
/// is still too long.
List<String> _split(String text) {
  final out = <String>[];
  var current = '';
  void flush() {
    if (current.isNotEmpty) out.add(current);
    current = '';
  }

  for (var part in text.split(RegExp(r'(?<=[.!?।|;:])\s+'))) {
    while (part.length > speechChunkLength) {
      flush();
      var cut = part.lastIndexOf(' ', speechChunkLength);
      if (cut <= 0) cut = speechChunkLength;
      out.add(part.substring(0, cut).trim());
      part = part.substring(cut).trim();
    }
    if (current.length + part.length + 1 > speechChunkLength) flush();
    if (part.isNotEmpty) current = current.isEmpty ? part : '$current $part';
  }
  flush();
  return out;
}

/// A lesson (the markdown subset of content/PROMPT.md) as spoken pieces.
List<SpeechChunk> lessonSpeech(String markdown) {
  final out = <SpeechChunk>[];
  for (final raw in markdown.replaceAll('\r', '').split('\n')) {
    final line = raw.trim();
    if (line.isEmpty) continue;
    final heading = line.startsWith('#');
    final text = _plain(line.replaceFirst(RegExp(r'^(#+|[-*]|\d+\.)\s+'), ''));
    if (text.isEmpty) continue;
    final parts = _split(text);
    for (final (i, p) in parts.indexed) {
      out.add(
        SpeechChunk(p, pauseSeconds: heading && i == parts.length - 1 ? 1 : 0),
      );
    }
  }
  return out;
}

/// A question read aloud: question, options, time to think, answer, reason.
List<SpeechChunk> questionSpeech(
  Question q, {
  required int number,
  required String language,
  int thinkSeconds = 4,
}) {
  final or = language == 'or';
  final options = [
    for (final (i, o) in q.options.indexed)
      '${String.fromCharCode(65 + i)}. ${_plain(o)}.',
  ].join(' ');
  final answer =
      '${String.fromCharCode(65 + q.correctIndex)}. '
      '${_plain(q.options[q.correctIndex])}.';
  final ask = _split(
    '${or ? 'ପ୍ରଶ୍ନ' : 'Question'} $number. ${_plain(q.text)} $options',
  );
  return [
    for (final (i, p) in ask.indexed)
      SpeechChunk(p, pauseSeconds: i == ask.length - 1 ? thinkSeconds : 0),
    SpeechChunk('${or ? 'ଉତ୍ତର' : 'Answer'}: $answer', pauseSeconds: 1),
    for (final p in _split(_plain(q.explanation))) SpeechChunk(p),
  ];
}
