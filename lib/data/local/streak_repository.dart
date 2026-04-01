import 'package:hive_flutter/hive_flutter.dart';

/// Tracks the user's daily reading streak.
/// Increments once per day when the app is opened.
/// Resets to 0 if a day is missed.
class StreakRepository {
  static const String _boxName      = 'streak';
  static const String _streakKey    = 'current_streak';
  static const String _lastOpenKey  = 'last_open_date';

  Box get _box => Hive.box(_boxName);

  // ── Box lifecycle ─────────────────────────────────────────────────────────

  static Future<void> openBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox(_boxName);
    }
  }

  // ── Read ──────────────────────────────────────────────────────────────────

  int get currentStreak =>
      _box.get(_streakKey, defaultValue: 0) as int;

  String? get _lastOpenDate =>
      _box.get(_lastOpenKey) as String?;

  // ── Record open ───────────────────────────────────────────────────────────

  Future<void> recordOpen() async {
    final today     = _todayKey;
    final lastOpen  = _lastOpenDate;

    // Already recorded today — do nothing
    if (lastOpen == today) return;

    final yesterday = _dateKey(
      DateTime.now().subtract(const Duration(days: 1)),
    );

    if (lastOpen == yesterday) {
      // Consecutive day — increment streak
      await _box.put(_streakKey, currentStreak + 1);
    } else {
      // Missed a day or first ever open — reset to 1
      await _box.put(_streakKey, 1);
    }

    await _box.put(_lastOpenKey, today);
  }

  // ── Reset (dev helper) ────────────────────────────────────────────────────

  Future<void> reset() async {
    await _box.put(_streakKey,   0);
    await _box.put(_lastOpenKey, null);
  }

  // ── Date helpers ──────────────────────────────────────────────────────────

  static String get _todayKey => _dateKey(DateTime.now());

  static String _dateKey(DateTime dt) {
    return '${dt.year}-'
        '${dt.month.toString().padLeft(2, '0')}-'
        '${dt.day.toString().padLeft(2, '0')}';
  }
}