import 'package:hive_flutter/hive_flutter.dart';

/// Stores the verified Whop license key locally.
/// Re-verified against Whop API on every app open.
class LicenseRepository {
  static const String _boxName       = 'license';
  static const String _keyLicense    = 'license_key';
  static const String _keyExpiresAt  = 'expires_at';
  static const String _keyVerifiedAt = 'verified_at';

  Box get _box => Hive.box(_boxName);

  // ── Box lifecycle ─────────────────────────────────────────────────────────

  static Future<void> openBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox(_boxName);
    }
  }

  // ── Read ──────────────────────────────────────────────────────────────────

  String? get licenseKey =>
      _box.get(_keyLicense) as String?;

  bool get hasLicense =>
      licenseKey != null && licenseKey!.isNotEmpty;

  DateTime? get expiresAt {
    final ms = _box.get(_keyExpiresAt) as int?;
    return ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  DateTime? get lastVerifiedAt {
    final ms = _box.get(_keyVerifiedAt) as int?;
    return ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
  }

  /// Returns true if the last verification was less than 24 hours ago.
  /// We re-verify at most once per day to save API calls.
  bool get isRecentlyVerified {
    final last = lastVerifiedAt;
    if (last == null) return false;
    return DateTime.now().difference(last).inHours < 24;
  }

  // ── Write ─────────────────────────────────────────────────────────────────

  Future<void> saveLicense({
    required String   licenseKey,
    DateTime?         expiresAt,
  }) async {
    await _box.put(_keyLicense,    licenseKey);
    await _box.put(_keyVerifiedAt, DateTime.now().millisecondsSinceEpoch);
    if (expiresAt != null) {
      await _box.put(_keyExpiresAt, expiresAt.millisecondsSinceEpoch);
    }
  }

  Future<void> updateVerifiedAt() async {
    await _box.put(_keyVerifiedAt, DateTime.now().millisecondsSinceEpoch);
  }

  // ── Clear ─────────────────────────────────────────────────────────────────

  Future<void> clearLicense() async {
    await _box.deleteAll([_keyLicense, _keyExpiresAt, _keyVerifiedAt]);
  }
}