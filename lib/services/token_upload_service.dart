import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Writes the device FCM token to Firestore so the backend can
/// target individual devices with push notifications.
///
/// Document path : users/{token}
/// This is intentionally anonymous — no user auth required.
/// When you add authentication in a future step, migrate the
/// document path to users/{uid}/tokens/{token}.
class TokenUploadService {
  TokenUploadService._();
  static final TokenUploadService instance = TokenUploadService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> upload(String token) async {
    try {
      String appVersion = 'unknown';

      // package_info_plus may not be added yet — wrap safely
      try {
        final info = await PackageInfo.fromPlatform();
        appVersion = '${info.version}+${info.buildNumber}';
      } catch (_) {
        // Continue without version — not critical
      }

      await _db.collection('users').doc(token).set(
        {
          'token':      token,
          'platform':   Platform.isIOS ? 'ios' : 'android',
          'updatedAt':  FieldValue.serverTimestamp(),
          'appVersion': appVersion,
        },
        // Merge so we never wipe extra fields added server-side
        SetOptions(merge: true),
      );

      if (kDebugMode) print('[Token] Uploaded to Firestore ✓');

    } on FirebaseException catch (e) {
      if (kDebugMode) {
        print('[Token] Firestore error [${e.code}]: ${e.message}');
      }
    } catch (e) {
      if (kDebugMode) print('[Token] Upload failed: $e');
    }
  }
}