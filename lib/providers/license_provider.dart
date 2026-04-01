import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local/license_repository.dart';
import '../services/whop_service.dart';

// ── Repository provider ───────────────────────────────────────────────────────

final licenseRepositoryProvider = Provider<LicenseRepository>(
  (_) => LicenseRepository(),
);

// ── License state ─────────────────────────────────────────────────────────────

class LicenseState {
  final bool    isPremium;
  final bool    isLoading;
  final String? errorMessage;
  final String? licenseKey;

  const LicenseState({
    this.isPremium    = false,
    this.isLoading    = true,
    this.errorMessage,
    this.licenseKey,
  });

  LicenseState copyWith({
    bool?   isPremium,
    bool?   isLoading,
    String? errorMessage,
    String? licenseKey,
  }) =>
      LicenseState(
        isPremium:    isPremium    ?? this.isPremium,
        isLoading:    isLoading    ?? this.isLoading,
        errorMessage: errorMessage,
        licenseKey:   licenseKey   ?? this.licenseKey,
      );
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class LicenseNotifier extends AsyncNotifier<LicenseState> {
  late LicenseRepository _repo;

  @override
  Future<LicenseState> build() async {
    _repo = ref.read(licenseRepositoryProvider);
    return _checkLicense();
  }

  Future<LicenseState> _checkLicense() async {
    // No license saved locally — definitely free user
    if (!_repo.hasLicense) {
      return const LicenseState(isPremium: false, isLoading: false);
    }

    // License exists — check if we need to re-verify
    if (_repo.isRecentlyVerified) {
      // Verified within last 24 hours — trust the cache
      return LicenseState(
        isPremium:  true,
        isLoading:  false,
        licenseKey: _repo.licenseKey,
      );
    }

    // Re-verify against Whop API silently
    final result = await WhopService.instance
        .verifyLicense(_repo.licenseKey!);

    if (result.isValid) {
      await _repo.updateVerifiedAt();
      return LicenseState(
        isPremium:  true,
        isLoading:  false,
        licenseKey: _repo.licenseKey,
      );
    } else if (result.isNetworkError) {
      // No internet — give benefit of the doubt
      // User keeps access until we can verify
      return LicenseState(
        isPremium:  true,
        isLoading:  false,
        licenseKey: _repo.licenseKey,
      );
    } else {
      // Subscription cancelled or key revoked
      await _repo.clearLicense();
      return const LicenseState(
        isPremium:    false,
        isLoading:    false,
        errorMessage: 'Your subscription has ended. Resubscribe to unlock The Vault.',
      );
    }
  }

  // ── Activate a new license key ────────────────────────────────────────────

  Future<LicenseActivationResult> activateLicense(String key) async {
    state = AsyncValue.data(
      (state.valueOrNull ?? const LicenseState()).copyWith(
        isLoading: true,
      ),
    );

    final result = await WhopService.instance.verifyLicense(key);

    if (result.isValid) {
      await _repo.saveLicense(
        licenseKey: result.licenseKey!,
        expiresAt:  result.expiresAt,
      );
      state = AsyncValue.data(LicenseState(
        isPremium:  true,
        isLoading:  false,
        licenseKey: result.licenseKey,
      ));
      return LicenseActivationResult.success;
    } else if (result.isNetworkError) {
      state = AsyncValue.data(
        (state.valueOrNull ?? const LicenseState()).copyWith(
          isLoading:    false,
          errorMessage: result.errorMessage,
        ),
      );
      return LicenseActivationResult.networkError;
    } else {
      state = AsyncValue.data(
        (state.valueOrNull ?? const LicenseState()).copyWith(
          isLoading:    false,
          errorMessage: result.errorMessage,
        ),
      );
      return LicenseActivationResult.invalid;
    }
  }

  // ── Sign out / clear license ──────────────────────────────────────────────

  Future<void> clearLicense() async {
    await _repo.clearLicense();
    state = const AsyncValue.data(
      LicenseState(isPremium: false, isLoading: false),
    );
  }

  // ── Refresh ───────────────────────────────────────────────────────────────

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await _checkLicense());
  }
}

// ── Providers ─────────────────────────────────────────────────────────────────

final licenseProvider =
    AsyncNotifierProvider<LicenseNotifier, LicenseState>(
  LicenseNotifier.new,
);

// Convenience boolean — safe default is true during loading
// so premium users never see a flash of locked content
final isPremiumProvider = Provider<bool>((ref) {
  final async = ref.watch(licenseProvider);
  return async.when(
    loading: () => true,
    error:   (_, __) => false,
    data:    (state) => state.isPremium,
  );
});

// ── Activation result ─────────────────────────────────────────────────────────

enum LicenseActivationResult { success, invalid, networkError }