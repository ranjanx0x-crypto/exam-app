import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/settings/settings_repository.dart';

/// Play subscription product (Play Console → Monetize → Subscriptions) with
/// base plans `monthly` (Rs 49) and `yearly` (Rs 399). docs/RELEASE.md.
const premiumProductId = 'prepodisha_premium';

class PremiumPlan {
  const PremiumPlan({
    required this.id,
    required this.title,
    required this.price,
  });
  final String id;
  final String title;

  /// Localised price from Play, e.g. "₹49.00".
  final String price;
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
    var active = _state.active;
    var pending = false;
    for (final p in list) {
      if (p.productID != premiumProductId) continue;
      switch (p.status) {
        case PurchaseStatus.purchased || PurchaseStatus.restored:
          active = true;
        case PurchaseStatus.pending:
          pending = true;
        case PurchaseStatus.error || PurchaseStatus.canceled:
          break;
      }
      if (p.pendingCompletePurchase) await _iap.completePurchase(p);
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
