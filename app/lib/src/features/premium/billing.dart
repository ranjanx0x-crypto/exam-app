import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:in_app_purchase_android/billing_client_wrappers.dart'
    show PurchaseStateWrapper;
import 'package:in_app_purchase_android/in_app_purchase_android.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/settings/settings_repository.dart';

/// Play subscription product (Play Console → Monetize → Subscriptions) with
/// base plans `monthly` (Rs 49) and `yearly` (Rs 399). docs/RELEASE.md.
const premiumProductId = 'chakiri_sathi_premium';

enum PlanPeriod { monthly, yearly, other }

class PremiumPlan {
  const PremiumPlan({
    required this.id,
    required this.title,
    required this.price,
    this.period = PlanPeriod.other,
  });
  final String id;
  final String title;

  /// Localised price from Play, e.g. "₹49.00".
  final String price;
  final PlanPeriod period;
}

/// Period of a Play base plan id (`monthly`, `yearly`).
PlanPeriod planPeriod(ProductDetails d) {
  if (d is! GooglePlayProductDetails) return PlanPeriod.other;
  final i = d.subscriptionIndex;
  final offers = d.productDetails.subscriptionOfferDetails;
  if (i == null || offers == null) return PlanPeriod.other;
  return switch (offers[i].basePlanId) {
    'monthly' => PlanPeriod.monthly,
    'yearly' => PlanPeriod.yearly,
    _ => PlanPeriod.other,
  };
}

/// Whether a purchase gives Premium now. Restoring marks every purchase as
/// restored, also one whose payment is still pending, so Play's own state is
/// checked as well.
bool isPaid(PurchaseDetails p) {
  if (p is GooglePlayPurchaseDetails &&
      p.billingClientPurchase.purchaseState != PurchaseStateWrapper.purchased) {
    return false;
  }
  return p.status == PurchaseStatus.purchased ||
      p.status == PurchaseStatus.restored;
}

/// Premium after an update from Play. Restoring reports every running
/// subscription, so an empty or unpaid list ends Premium (subscription over);
/// a failed or cancelled purchase changes nothing.
bool premiumAfter(List<PurchaseDetails> list, {required bool before}) {
  if (list.any((p) => p.productID == premiumProductId && isPaid(p))) {
    return true;
  }
  final failed = list.any(
    (p) =>
        p.status == PurchaseStatus.error || p.status == PurchaseStatus.canceled,
  );
  return failed && before;
}

class PremiumState {
  const PremiumState({
    this.storeAvailable = false,
    this.plans = const [],
    this.active = false,
    this.pending = false,
    this.error,
  });

  final bool storeAvailable;
  final List<PremiumPlan> plans;

  /// The user has an active subscription (as reported by Play).
  final bool active;
  final bool pending;
  final String? error;

  /// Premium features are locked only once the product exists in Play
  /// (test/live). Before that, everything stays free.
  bool get enforced => plans.isNotEmpty;
  bool get unlocked => active || !enforced;

  PremiumState copyWith({
    bool? storeAvailable,
    List<PremiumPlan>? plans,
    bool? active,
    bool? pending,
    String? error,
  }) => PremiumState(
    storeAvailable: storeAvailable ?? this.storeAvailable,
    plans: plans ?? this.plans,
    active: active ?? this.active,
    pending: pending ?? this.pending,
    error: error,
  );
}

abstract interface class BillingService {
  Stream<PremiumState> get states;
  PremiumState get state;
  Future<void> buy(String planId);
  Future<void> restore();
  void dispose();
}

/// No store (tests, desktop, store missing): everything free.
class NoBillingService implements BillingService {
  NoBillingService([this.state = const PremiumState()]);
  @override
  final PremiumState state;
  @override
  Stream<PremiumState> get states => Stream.value(state);
  @override
  Future<void> buy(String planId) async {}
  @override
  Future<void> restore() async {}
  @override
  void dispose() {}
}

/// Google Play Billing via in_app_purchase. Purchases are acknowledged on
/// device; the active flag is cached so the app works offline. Server-side
/// receipt verification needs Cloud Functions (Blaze) and writes
/// entitlements/{uid} (rules: hasPremium) for premium question sets.
class PlayBillingService implements BillingService {
  PlayBillingService(this._prefs, [InAppPurchase? iap])
    : _iap = iap ?? InAppPurchase.instance {
    _state = PremiumState(active: _prefs.getBool(_activeKey) ?? false);
    _sub = _iap.purchaseStream.listen(
      _onPurchases,
      onError: (Object e) {
        _emit(_state.copyWith(pending: false, error: '$e'));
      },
    );
    unawaited(_load());
  }

  static const _activeKey = 'premium.active';
  final SharedPreferences _prefs;
  final InAppPurchase _iap;
  final _ctrl = StreamController<PremiumState>.broadcast();
  late PremiumState _state;
  late final StreamSubscription<List<PurchaseDetails>> _sub;
  final _details = <String, ProductDetails>{};

  @override
  PremiumState get state => _state;
  @override
  Stream<PremiumState> get states async* {
    yield _state;
    yield* _ctrl.stream;
  }

  void _emit(PremiumState s) {
    _state = s;
    _ctrl.add(s);
  }

  Future<void> _load() async {
    try {
      if (!await _iap.isAvailable()) return;
      final r = await _iap.queryProductDetails({premiumProductId});
      _details
        ..clear()
        ..addEntries(r.productDetails.map((p) => MapEntry(p.id + p.price, p)));
      _emit(
        _state.copyWith(
          storeAvailable: true,
          plans: [
            for (final e in _details.entries)
              PremiumPlan(
                id: e.key,
                title: e.value.title,
                price: e.value.price,
                period: planPeriod(e.value),
              ),
          ],
        ),
      );
      await _iap.restorePurchases();
    } catch (e) {
      _emit(_state.copyWith(error: '$e'));
    }
  }

  Future<void> _onPurchases(List<PurchaseDetails> list) async {
    final active = premiumAfter(list, before: _state.active);
    final pending = list.any(
      (p) =>
          p.productID == premiumProductId &&
          (p.status == PurchaseStatus.pending ||
              p.status == PurchaseStatus.restored && !isPaid(p)),
    );
    for (final p in list) {
      if (p.pendingCompletePurchase && isPaid(p)) {
        await _iap.completePurchase(p);
      }
    }
    await _prefs.setBool(_activeKey, active);
    _emit(_state.copyWith(active: active, pending: pending));
  }

  @override
  Future<void> buy(String planId) async {
    final d = _details[planId];
    if (d == null) return;
    await _iap.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: d),
    );
  }

  @override
  Future<void> restore() => _iap.restorePurchases();

  @override
  void dispose() {
    _sub.cancel();
    _ctrl.close();
  }
}

final billingServiceProvider = Provider<BillingService>((ref) {
  final s = Platform.isAndroid
      ? PlayBillingService(ref.watch(sharedPreferencesProvider))
      : NoBillingService();
  ref.onDispose(s.dispose);
  return s;
});

final premiumProvider = StreamProvider<PremiumState>(
  (ref) => ref.watch(billingServiceProvider).states,
);

/// Unlocked unless Play reports the product and no active subscription.
final premiumUnlockedProvider = Provider<bool>(
  (ref) => ref.watch(premiumProvider).value?.unlocked ?? true,
);

/// Whether to show ads: not for premium users.
final adsAllowedProvider = Provider<bool>(
  (ref) => !(ref.watch(premiumProvider).value?.active ?? false),
);
