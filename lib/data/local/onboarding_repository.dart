import 'package:hive_flutter/hive_flutter.dart';

/// Tracks whether the user has completed onboarding.
/// One boolean stored in Hive — checked on every app launch.
class OnboardingRepository {
  static const String _boxName  = 'onboarding';
  static const String _seenKey  = 'has_seen_onboarding';

  Box get _box => Hive.box(_boxName);

  static Future<void> openBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox(_boxName);
    }
  }

  bool get hasSeenOnboarding =>
      _box.get(_seenKey, defaultValue: false) as bool;

  Future<void> markOnboardingSeen() =>
      _box.put(_seenKey, true);

  /// Dev helper — call from a debug menu to re-trigger onboarding
  Future<void> resetOnboarding() =>
      _box.put(_seenKey, false);
}