import 'package:exam_app/src/features/home/home_screen.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each bank exam has its own short name and is in the Bank group', () {
    const names = {
      'ibps-probationary-officer-po-examination': 'IBPS PO',
      'ibps-clerk-customer-service-associate-examination': 'IBPS Clerk',
      'ibps-rrb-officer-scale-i-examination': 'RRB Officer',
      'ibps-rrb-office-assistant-examination': 'RRB Assistant',
      'sbi-probationary-officer-po-examination': 'SBI PO',
      'sbi-junior-associate-clerk-examination': 'SBI Clerk',
      'rbi-assistant-examination': 'RBI Assistant',
    };
    names.forEach((id, name) {
      expect(shortExamName(id), name);
      expect(examBoard(id), 'bank');
    });
  });
}
