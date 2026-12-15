import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../auth/auth_providers.dart';
import 'billing.dart';

/// AdMob unit ids. Defaults are Google's public TEST ids; real ids come
/// from the build (`--dart-define=ADMOB_BANNER_ID=...`), see docs/RELEASE.md.
abstract final class AdIds {
  static const banner = String.fromEnvironment(
    'ADMOB_BANNER_ID',
    defaultValue: 'ca-app-pub-3940256099942544/9214589741',
  );
  static bool get isTest => banner.startsWith('ca-app-pub-3940256099942544/');
}

/// Ad policy per user (DPDP Act + Families/Play policy, docs/DECISIONS.md):
/// minors (or unknown age) get non-personalised, child-safe ads only.
({bool nonPersonalized, bool underAge, String maxRating}) adPolicy({
  required String? ageGroup,
}) {
  final minor = ageGroup != 'adult';
  return (
    nonPersonalized: minor,
    underAge: minor,
    maxRating: minor ? MaxAdContentRating.pg : MaxAdContentRating.t,
  );
}

abstract interface class AdsService {
  /// Runs UMP consent (when required) and initialises the SDK. Returns
  /// whether ads may be requested.
  Future<bool> init({required String? ageGroup});
}

class NoAdsService implements AdsService {
  const NoAdsService();
  @override
  Future<bool> init({required String? ageGroup}) async => false;
}

class AdMobService implements AdsService {
  Future<bool>? _ready;

  @override
  Future<bool> init({required String? ageGroup}) =>
      _ready ??= _init(adPolicy(ageGroup: ageGroup));

  Future<bool> _init(
    ({bool nonPersonalized, bool underAge, String maxRating}) p,
  ) async {
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(
        ageRestrictedTreatment: p.underAge
            ? AgeRestrictedTreatment.teen
            : AgeRestrictedTreatment.unspecified,
        maxAdContentRating: p.maxRating,
      ),
    );
    final info = ConsentInformation.instance;
    final done = Completer<void>();
    info.requestConsentInfoUpdate(
      ConsentRequestParameters(tagForUnderAgeOfConsent: p.underAge),
      () async {
        await ConsentForm.loadAndShowConsentFormIfRequired((_) {});
        if (!done.isCompleted) done.complete();
      },
      (_) {
        if (!done.isCompleted) done.complete();
      },
    );
    await done.future.timeout(const Duration(seconds: 20), onTimeout: () {});
    if (!await info.canRequestAds()) return false;
    await MobileAds.instance.initialize();
    return true;
  }
}

final adsServiceProvider = Provider<AdsService>(
  (ref) => Platform.isAndroid ? AdMobService() : const NoAdsService(),
);

/// Ads may be shown: consent done, SDK ready, user not premium.
final adsReadyProvider = FutureProvider<bool>((ref) async {
  if (!ref.watch(adsAllowedProvider)) return false;
  final age = ref.watch(userProfileProvider.select((p) => p.value?.ageGroup));
  if (age == null) return false;
  return ref.watch(adsServiceProvider).init(ageGroup: age);
});

/// Adaptive banner; renders nothing when ads are off (premium, no consent,
/// tests, desktop).
class AdBanner extends ConsumerStatefulWidget {
  const AdBanner({super.key});

  @override
  ConsumerState<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends ConsumerState<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_ad != null) return;
    final width = MediaQuery.sizeOf(context).width.truncate();
    final size = await AdSize.getLargeAnchoredAdaptiveBannerAdSize(width);
    if (!mounted || size == null) return;
    final minor = ref.read(userProfileProvider).value?.ageGroup != 'adult';
    _ad = BannerAd(
      adUnitId: AdIds.banner,
      size: size,
      request: AdRequest(nonPersonalizedAds: minor),
      listener: BannerAdListener(
        onAdLoaded: (_) => mounted ? setState(() => _loaded = true) : null,
        onAdFailedToLoad: (ad, _) => ad.dispose(),
      ),
    )..load();
  }

  @override
  Widget build(BuildContext context) {
    final ready = ref.watch(adsReadyProvider).value ?? false;
    if (!ready) return const SizedBox.shrink();
    if (_ad == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
    final ad = _ad;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    return SafeArea(
      top: false,
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
