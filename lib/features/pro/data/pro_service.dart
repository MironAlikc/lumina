import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// Lumina Pro via RevenueCat.
///
/// Keys come from `--dart-define=REVENUECAT_IOS_KEY=…` /
/// `REVENUECAT_ANDROID_KEY=…`. Without a key the app runs as the free
/// version: nothing crashes, purchases are simply unavailable.
///
/// Debug only: `--dart-define=LUMINA_DEV_PRO=true` unlocks Pro to test
/// gated features without a purchase. Ignored in release builds.
///
/// Closed testing only: `--dart-define=LUMINA_TESTER_PRO=true` unlocks Pro in
/// a release build too. Such a build says "TEST" next to the version in
/// Settings and must never be promoted to production.
class ProService {
  static const entitlementId = 'pro';
  static const _iosKey = String.fromEnvironment('REVENUECAT_IOS_KEY');
  static const _androidKey = String.fromEnvironment('REVENUECAT_ANDROID_KEY');
  static const _devPro = bool.fromEnvironment('LUMINA_DEV_PRO');

  static const isTesterBuild = bool.fromEnvironment('LUMINA_TESTER_PRO');

  bool _configured = false;

  /// Store purchases can be made on this build.
  bool get isAvailable => _configured;

  static bool get devUnlocked => isTesterBuild || (kDebugMode && _devPro);

  Future<void> init() async {
    if (kIsWeb) return;
    final key = switch (defaultTargetPlatform) {
      TargetPlatform.iOS || TargetPlatform.macOS => _iosKey,
      TargetPlatform.android => _androidKey,
      _ => '',
    };
    if (key.isEmpty) {
      debugPrint('RevenueCat skipped: no API key for this platform');
      return;
    }
    try {
      if (kDebugMode) await Purchases.setLogLevel(LogLevel.info);
      await Purchases.configure(PurchasesConfiguration(key));
      _configured = true;
    } catch (e, st) {
      debugPrint('RevenueCat init failed, free mode: $e\n$st');
    }
  }

  static bool _hasPro(CustomerInfo info) =>
      info.entitlements.active.containsKey(entitlementId);

  /// Works offline too: the SDK answers from its cache.
  Future<bool> isPro() async {
    if (devUnlocked) return true;
    if (!_configured) return false;
    try {
      return _hasPro(await Purchases.getCustomerInfo());
    } catch (e) {
      debugPrint('RevenueCat customer info failed: $e');
      return false;
    }
  }

  /// Renewals, refunds and purchases on other devices arrive here.
  void listen(ValueChanged<bool> onChange) {
    if (!_configured) return;
    Purchases.addCustomerInfoUpdateListener(
      (i) => onChange(devUnlocked || _hasPro(i)),
    );
  }

  Future<List<Package>> packages() async {
    if (!_configured) return const [];
    final offerings = await Purchases.getOfferings();
    return offerings.current?.availablePackages ?? const [];
  }

  /// `true` if Pro is active afterwards; `false` if the user cancelled.
  /// Other store errors are rethrown as [PlatformException].
  Future<bool> purchase(Package package) async {
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      return _hasPro(result.customerInfo);
    } on PlatformException catch (e) {
      if (PurchasesErrorHelper.getErrorCode(e) ==
          PurchasesErrorCode.purchaseCancelledError) {
        return false;
      }
      rethrow;
    }
  }

  Future<bool> restore() async {
    if (!_configured) return false;
    return _hasPro(await Purchases.restorePurchases());
  }
}
