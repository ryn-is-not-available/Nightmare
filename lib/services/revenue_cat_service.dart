import 'dart:async'; // Added to support StreamController
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// Single entry point for all RevenueCat operations.
/// Never call Purchases.* directly from UI — always go through this class.
class RevenueCatService {
  RevenueCatService._();
  static final RevenueCatService instance = RevenueCatService._();

  // ── Replace these with your real keys from app.revenuecat.com ────────────
  static const _androidKey = 'test_ffGBBBTjVORmzfLgBLbpAppfTiN';
  static const _iosKey     = 'test_ffGBBBTjVORmzfLgBLbpAppfTiN';

  // ── Entitlement IDs — must match exactly what you typed in RC dashboard ──
  static const entitlementPremium = 'Nightmare Daily Pro';
  static const entitlementAdFree  = 'ad_free';

  // ── Customer Info Stream Controller ──────────────────────────────────────
  static final StreamController<CustomerInfo> _customerInfoController =
      StreamController<CustomerInfo>.broadcast();

  // ── Init ──────────────────────────────────────────────────────────────────

  Future<void> initialize() async {
    await Purchases.setLogLevel(
      kDebugMode ? LogLevel.debug : LogLevel.error,
    );

    final config = PurchasesConfiguration(
      Platform.isIOS ? _iosKey : _androidKey,
    );

    await Purchases.configure(config);

    // Tell RevenueCat to send updates directly into our stream
    Purchases.addCustomerInfoUpdateListener((info) {
      _customerInfoController.add(info);
    });

    if (kDebugMode) print('[RC] RevenueCat initialized');
  }

  // ── Entitlement checks ────────────────────────────────────────────────────

  Future<bool> get isPremium async {
    try {
      final info = await Purchases.getCustomerInfo();
      return info.entitlements.active.containsKey(entitlementPremium);
    } catch (e) {
      if (kDebugMode) print('[RC] isPremium check failed: $e');
      return false;
    }
  }

  Future<bool> get isAdFree async {
    try {
      final info = await Purchases.getCustomerInfo();
      return info.entitlements.active.containsKey(entitlementAdFree) ||
             info.entitlements.active.containsKey(entitlementPremium);
    } catch (e) {
      if (kDebugMode) print('[RC] isAdFree check failed: $e');
      return false;
    }
  }

  // ── Fetch available offerings ─────────────────────────────────────────────
  // Offerings are configured in the RC dashboard and map to your
  // Play Store / App Store subscription products.

  Future<Offerings?> fetchOfferings() async {
    try {
      final offerings = await Purchases.getOfferings();
      if (kDebugMode) {
        print('[RC] Offerings fetched: '
            '${offerings.current?.availablePackages.length} packages');
      }
      return offerings;
    } catch (e) {
      if (kDebugMode) print('[RC] fetchOfferings failed: $e');
      return null;
    }
  }

  // ── Purchase ──────────────────────────────────────────────────────────────

  /// Returns updated [CustomerInfo] on success.
  /// Throws [PurchasesErrorCode] on failure — caller handles UI.
  Future<CustomerInfo> purchase(Package package) async {
    // NEW WAY: Wrap the package in PurchaseParams
    final params = PurchaseParams.package(package);

    // NEW WAY: The method returns a PurchaseResult now
    final purchaseResult = await Purchases.purchase(params);

    // Extract the CustomerInfo from the result
    final customerInfo = purchaseResult.customerInfo;

    if (kDebugMode) {
      print('[RC] Purchase success: '
          '${customerInfo.entitlements.active.keys.toList()}');
    }
    return customerInfo;
  }

  // ── Restore ───────────────────────────────────────────────────────────────

  Future<CustomerInfo> restorePurchases() async {
    final result = await Purchases.restorePurchases();
    if (kDebugMode) {
      print('[RC] Restore success: '
          '${result.entitlements.active.keys.toList()}');
    }
    return result;
  }

  // ── Customer info stream ──────────────────────────────────────────────────
  // Riverpod listens to this to reactively update premium status
  // when a purchase completes or is revoked.

  Stream<CustomerInfo> get customerInfoStream => _customerInfoController.stream;
}