import 'package:exam_app/src/features/content/set_card.dart';
import 'package:exam_app/src/features/premium/ads.dart';
import 'package:exam_app/src/features/premium/billing.dart';
import 'package:exam_app/src/l10n/app_localizations.dart';
import 'package:exam_core/exam_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:material_ui/material_ui.dart';

import 'content_flow_test.dart' show user;
import 'mock_flow_test.dart' show contentWithGuide, openMock;
import 'widget_test.dart' show pumpApp;

const plans = [
  PremiumPlan(
    id: 'monthly',
    title: 'Monthly',
    price: '₹49.00',
    period: PlanPeriod.monthly,
  ),
  PremiumPlan(
    id: 'yearly',
    title: 'Yearly',
    price: '₹399.00',
    period: PlanPeriod.yearly,
  ),
];

void main() {
  test('premium is enforced only once Play has the product', () {
    expect(const PremiumState().unlocked, isTrue);
    expect(const PremiumState(plans: plans).unlocked, isFalse);
    expect(const PremiumState(plans: plans, active: true).unlocked, isTrue);
  });

  PurchaseDetails buy(PurchaseStatus s, {String id = premiumProductId}) =>
      PurchaseDetails(
        productID: id,
        verificationData: PurchaseVerificationData(
          localVerificationData: '',
          serverVerificationData: '',
          source: 'test',
        ),
        transactionDate: null,
        status: s,
      );

  test('premium follows what Play reports', () {
    bool after(List<PurchaseDetails> l, bool before) =>
        premiumAfter(l, before: before);
    expect(after([buy(PurchaseStatus.purchased)], false), isTrue);
    expect(after([buy(PurchaseStatus.restored)], false), isTrue);
    expect(after([buy(PurchaseStatus.pending)], false), isFalse);
    expect(after([buy(PurchaseStatus.purchased, id: 'x')], false), isFalse);
    // Subscription over: a restore reports nothing.
    expect(after([], true), isFalse);
    // A cancelled purchase sheet does not take Premium away.
    expect(after([buy(PurchaseStatus.canceled, id: '')], true), isTrue);
  });

  for (final (name, state, opens) in [
    ('not on sale', const PremiumState(), true),
    ('on sale', const PremiumState(storeAvailable: true, plans: plans), false),
    (
      'bought',
      const PremiumState(storeAvailable: true, plans: plans, active: true),
      true,
    ),
  ]) {
    testWidgets('extra topic test, Premium $name', (tester) async {
      const s = SetSummary(
        id: 's2',
        title: LocalizedText({'en': 'Test 2'}),
        questionCount: 15,
        premium: false,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            billingServiceProvider.overrideWithValue(NoBillingService(state)),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: SetCard(set: s, extra: true)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('exam.set.locked.s2')),
        opens ? findsNothing : findsOneWidget,
      );
      expect(
        find.text('Start full test'),
        opens ? findsOneWidget : findsNothing,
      );
    });
  }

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
    expect(find.text('1 year · ₹399.00'), findsOneWidget);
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
