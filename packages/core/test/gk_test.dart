import 'package:exam_core/exam_core.dart';
import 'package:test/test.dart';

void main() {
  test('day: bad items are skipped, quiz falls back to English', () {
    final d = GkDay.tryParse({
      'date': '2026-12-31',
      'news': [
        {
          'area': 'odisha',
          'title': {'en': 'A'},
          'text': {'en': 'B'},
          'source': 'PIB',
        },
        {
          'area': 'odisha',
          'title': {'en': 'No source'},
          'text': {'en': 'B'},
        },
        {
          'area': 'gossip',
          'title': {'en': 'A'},
          'text': {'en': 'B'},
          'source': 'X',
        },
        'junk',
      ],
      'facts': [
        {
          'title': {'en': 'F'},
          'text': {'en': 'G', 'or': 'ଗ'},
        },
        {'title': 5},
      ],
      'quiz': {'en': 'q-en'},
    })!;
    expect(d.date, DateTime(2026, 12, 31));
    expect(d.news.single.title.resolve('or'), 'A');
    expect(d.facts.single.text.resolve('or'), 'ଗ');
    expect(d.quizFor('or'), 'q-en');
    expect(GkDay.tryParse({'date': 'today'}), isNull);
    expect(GkDay.tryParse({'date': '2026-12-31'})!.quizFor('en'), isNull);
  });

  test('chapter without a body is rejected', () {
    expect(GkChapter.tryParse('c', {'title': 'T'}), isNull);
    expect(
      GkChapter.tryParse('c', {
        'order': 2,
        'title': 'T',
        'body': '# P\nx',
      })!.order,
      2,
    );
  });
}
