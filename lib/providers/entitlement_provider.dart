import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../services/revenue_cat_service.dart';

// ── Entitlement state ─────────────────────────────────────────────────────────

class EntitlementState {
  final bool isPremium;
  final bool isAdFree;
  final bool isLoading;
  final String? error;

  const EntitlementState({
    this.isPremium = false,
    this.isAdFree  = false,
    this.isLoading = true,
    this.error,
  });

  // Premium users are always also ad-free
  bool get hasFullAccess => isPremium;
  bool get hasAdFree     => isAdFree || isPremium;

  EntitlementState copyWith({
    bool?   isPremium,
    bool?   isAdFree,
    bool?   isLoading,
    String? error,
  }) =>
      EntitlementState(
        isPremium: isPremium ?? this.isPremium,
        isAdFree:  isAdFree  ?? this.isAdFree,
        isLoading: isLoading ?? this.isLoading,
        error:     error,
      );
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class EntitlementNotifier extends AsyncNotifier<EntitlementState> {
  @override
  Future<EntitlementState> build() async {
    return _fetchStatus();
  }

  Future<EntitlementState> _fetchStatus() async {
    try {
      final info      = await Purchases.getCustomerInfo();
      final isPremium = info.entitlements.active
          .containsKey(RevenueCatService.entitlementPremium);
      final isAdFree  = info.entitlements.active
          .containsKey(RevenueCatService.entitlementAdFree);

      return EntitlementState(
        isPremium: isPremium,
        isAdFree:  isAdFree || isPremium,
        isLoading: false,
      );
    } catch (e) {
      // On error default to free — never accidentally lock a paying user out
      return EntitlementState(
        isPremium: false,
        isAdFree:  false,
        isLoading: false,
        error:     e.toString(),
      );
    }
  }

  // ── Called after purchase or restore completes ────────────────────────────

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await _fetchStatus());
  }

  // ── Purchase a package ────────────────────────────────────────────────────

  Future<bool> purchase(Package package) async {
    try {
      state = AsyncValue.data(
        (state.valueOrNull ?? const EntitlementState())
            .copyWith(isLoading: true),
      );
      await RevenueCatService.instance.purchase(package);
      await refresh();
      return true;
    } catch (e) {
      state = AsyncValue.data(
        (state.valueOrNull ?? const EntitlementState()).copyWith(
          isLoading: false,
          error:     e.toString(),
        ),
      );
      return false;
    }
  }

  // ── Restore purchases ─────────────────────────────────────────────────────

  Future<bool> restore() async {
    try {
      state = AsyncValue.data(
        (state.valueOrNull ?? const EntitlementState())
            .copyWith(isLoading: true),
      );
      await RevenueCatService.instance.restorePurchases();
      await refresh();
      return true;
    } catch (e) {
      state = AsyncValue.data(
        (state.valueOrNull ?? const EntitlementState()).copyWith(
          isLoading: false,
          error:     e.toString(),
        ),
      );
      return false;
    }
  }
}

// ── Providers ─────────────────────────────────────────────────────────────────

final entitlementProvider =
    AsyncNotifierProvider<EntitlementNotifier, EntitlementState>(
  EntitlementNotifier.new,
);

// ── Convenience booleans ──────────────────────────────────────────────────────
// Default to true while loading — never flash a lock at a paying user.
// Once RevenueCat responds, use the real value.

final isPremiumProvider = Provider<bool>((ref) {
  final async = ref.watch(entitlementProvider);
  return async.when(
    loading: () => true,               // ← assume premium until we know
    error:   (_, __) => false,         // ← on error default to free
    data:    (state) => state.isPremium,
  );
});

final isAdFreeProvider = Provider<bool>((ref) {
  final async = ref.watch(entitlementProvider);
  return async.when(
    loading: () => true,               // ← assume premium until we know
    error:   (_, __) => false,
    data:    (state) => state.isAdFree,
  );
});