import 'package:exam_core/exam_core.dart';
import 'package:test/test.dart';

void main() {
  test('parses valid events only and orders upcoming then past', () {
    final ev = eventsFrom('e', {
      'examName': {'en': 'OSSC CGL', 'or': 'ଓଏସଏସସି'},
      'events': [
        {
          'type': 'exam',
          'date': '2027-01-20',
          'title': {'en': 'Prelims'},
          'sourceUrl': 'https://ossc.gov.in/a',
        },
        {
          'type': 'lastDate',
          'date': '2026-12-30',
          'title': {'en': 'Apply by'},
          'sourceUrl': 'https://ossc.gov.in/b',
        },
        {
          'type': 'notification',
          'date': '2026-11-01',
          'title': {'en': 'Advt'},
          'sourceUrl': 'https://ossc.gov.in/c',
        },
        {
          'type': 'result',
          'date': '2025-01-01',
          'title': {'en': 'Old'},
          'sourceUrl': 'https://ossc.gov.in/d',
        },
        {
          'type': 'exam',
          'date': '2027-01-20',
          'title': {'en': 'No source'},
        },
        {
          'type': 'exam',
          'date': '2027-01-20',
          'title': {'en': 'Insecure'},
          'sourceUrl': 'http://x',
        },
        {
          'type': 'party',
          'date': '2027-01-20',
          'title': {'en': 'x'},
          'sourceUrl': 'https://x',
        },
        {
          'type': 'exam',
          'date': '20-1-2027',
          'title': {'en': 'x'},
          'sourceUrl': 'https://x',
        },
      ],
    });
    expect(ev.length, 4);
    final view = calendarView(ev, DateTime(2026, 12, 15, 18));
    expect(view.map((e) => e.title.resolve('en')), [
      'Apply by',
      'Prelims',
      'Advt',
    ]);
    expect(view.first.daysFrom(DateTime(2026, 12, 15, 18)), 15);
    expect(view.first.examName.resolve('or'), 'ଓଏସଏସସି');
  });
}
