import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Handles all Whop license key verification.
/// No server needed — verification happens client-side
/// against the Whop API directly.
class WhopService {
  WhopService._();
  static final WhopService instance = WhopService._();

  // ── Whop config ───────────────────────────────────────────────────────────
  static const _checkoutUrl =
      'https://whop.com/nightmare-daily/the-abyss-tier';

  static const _apiKey =
      'apik_KkctuU7f7W3R1_C4704646_C_c7fc08dde9e5651858ada789c851e6e37fe8cf62840b97bd452fdc9d629d0b';

  static const _baseUrl = 'https://api.whop.com/api/v2';

  // ── Public checkout URL ───────────────────────────────────────────────────

  static String get checkoutUrl => _checkoutUrl;

  // ── License key verification ──────────────────────────────────────────────

  /// Verifies a license key against the Whop API.
  /// Returns [WhopVerificationResult] with status and details.
  Future<WhopVerificationResult> verifyLicense(String licenseKey) async {
    if (licenseKey.trim().isEmpty) {
      return WhopVerificationResult.invalid('License key cannot be empty.');
    }

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/memberships/validate_license'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type':  'application/json',
        },
        body: jsonEncode({
          'license_key': licenseKey.trim(),
        }),
      ).timeout(const Duration(seconds: 10));

      if (kDebugMode) {
        print('[Whop] Verify response: ${response.statusCode}');
        print('[Whop] Body: ${response.body}');
      }

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final valid = data['valid'] as bool? ?? false;

        if (valid) {
          final expiresAt = data['expires_at'] as int?;
          return WhopVerificationResult.valid(
            licenseKey:  licenseKey.trim(),
            expiresAt:   expiresAt != null
                ? DateTime.fromMillisecondsSinceEpoch(expiresAt * 1000)
                : null,
          );
        } else {
          final reason = data['error'] as String? ??
              'Subscription not active.';
          return WhopVerificationResult.invalid(reason);
        }
      } else if (response.statusCode == 404) {
        return WhopVerificationResult.invalid(
          'License key not found. Check your key and try again.',
        );
      } else if (response.statusCode == 401) {
        return WhopVerificationResult.invalid(
          'Verification failed. Please try again.',
        );
      } else {
        return WhopVerificationResult.invalid(
          'Server error (${response.statusCode}). Try again later.',
        );
      }
    } on http.ClientException catch (e) {
      if (kDebugMode) print('[Whop] Network error: $e');
      return WhopVerificationResult.networkError();
    } catch (e) {
      if (kDebugMode) print('[Whop] Unexpected error: $e');
      return WhopVerificationResult.networkError();
    }
  }
}

// ── Result model ──────────────────────────────────────────────────────────────

enum WhopVerificationStatus { valid, invalid, networkError }

class WhopVerificationResult {
  final WhopVerificationStatus status;
  final String?                licenseKey;
  final DateTime?              expiresAt;
  final String?                errorMessage;

  const WhopVerificationResult._({
    required this.status,
    this.licenseKey,
    this.expiresAt,
    this.errorMessage,
  });

  factory WhopVerificationResult.valid({
    required String  licenseKey,
    DateTime?        expiresAt,
  }) =>
      WhopVerificationResult._(
        status:     WhopVerificationStatus.valid,
        licenseKey: licenseKey,
        expiresAt:  expiresAt,
      );

  factory WhopVerificationResult.invalid(String message) =>
      WhopVerificationResult._(
        status:       WhopVerificationStatus.invalid,
        errorMessage: message,
      );

  factory WhopVerificationResult.networkError() =>
      WhopVerificationResult._(
        status:       WhopVerificationStatus.networkError,
        errorMessage: 'No internet connection. Check your connection and try again.',
      );

  bool get isValid       => status == WhopVerificationStatus.valid;
  bool get isInvalid     => status == WhopVerificationStatus.invalid;
  bool get isNetworkError => status == WhopVerificationStatus.networkError;
}