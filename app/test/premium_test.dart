import 'package:exam_app/src/features/premium/ads.dart';
import 'package:exam_app/src/features/premium/billing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import 'content_flow_test.dart' show user;
import 'mock_flow_test.dart' show contentWithGuide, openMock;
import 'widget_test.dart' show pumpApp;

const plans = [
  PremiumPlan(id: 'monthly', title: 'Monthly', price: '₹49.00'),
  PremiumPlan(id: 'yearly', title: 'Yearly', price: '₹399.00'),
];

void main() {
  test('premium is enforced only once Play has the product', () {
    expect(const PremiumState().unlocked, isTrue);
    expect(const PremiumState(plans: plans).unlocked, isFalse);
    expect(const PremiumState(plans: plans, active: true).unlocked, isTrue);
  });

  test('ads: minors and unknown age get non-personalised, PG ads', () {
    final minor = adPolicy(ageGroup: 'minor');
    expect(minor.nonPersonalized, isTrue);
    expect(minor.maxRating, MaxAdContentRating.pg);
    expect(adPolicy(ageGroup: null).nonPersonalized, isTrue);
    final adult = adPolicy(ageGroup: 'adult');
    expect(adult.nonPersonalized, isFalse);
    expect(AdIds.isTest, isTrue);
  });

  testWidgets('mock locked when premium is on sale and not bought', (
    tester,
  ) async {
    await pumpApp(
      tester,
      signedIn: user,
      content: contentWithGuide(),
      premium: const PremiumState(storeAvailable: true, plans: plans),
    );
    await openMock(tester);
    expect(find.byKey(const Key('mock.start')), findsNothing);
    await tester.tap(find.byKey(const Key('mock.locked')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('premium.buy.monthly')), findsOneWidget);
    expect(find.text('Yearly · ₹399.00'), findsOneWidget);
    expect(find.byKey(const Key('premium.restore')), findsOneWidget);
  });

  testWidgets('pattern test 1 stays free as a sample', (tester) async {
    await pumpApp(
      tester,
      signedIn: user,
      content: contentWithGuide(),
      premium: const PremiumState(storeAvailable: true, plans: plans),
    );
    GoRouter.of(tester.element(find.byType(Scaffold).first))
        .push('/mock/e1?pattern=1');
    await tester.pumpAndSettle();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mock.start')), findsOneWidget);
  });

  testWidgets('before Play has the product: everything free, test mode', (
    tester,
  ) async {
    await pumpApp(tester, signedIn: user, content: contentWithGuide());
    await openMock(tester);
    expect(find.byKey(const Key('mock.start')), findsOneWidget);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push('/premium');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('premium.testMode')), findsOneWidget);
  });
}
