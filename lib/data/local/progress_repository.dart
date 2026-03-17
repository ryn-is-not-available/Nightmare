import 'package:hive_flutter/hive_flutter.dart';

/// Persists and retrieves per-story audio playback positions.
///
/// Key format : progress_{storyId}
/// Value      : milliseconds as int
///
/// Stories are pruned automatically after [keepDays] to avoid
/// unbounded storage growth on long-term installs.
class ProgressRepository {
  static const String _boxName  = 'progress';
  static const String _keyPrefix = 'progress_';

  Box get _box => Hive.box(_boxName);

  // ── Box lifecycle ─────────────────────────────────────────────────────────

  static Future<void> openBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox(_boxName);
    }
  }

  // ── Read ──────────────────────────────────────────────────────────────────

  /// Returns the saved position for [storyId], or [Duration.zero] if none.
  Duration loadPosition(String storyId) {
    final ms = _box.get(_keyPrefix + storyId) as int?;
    if (ms == null || ms <= 0) return Duration.zero;
    return Duration(milliseconds: ms);
  }

  bool hasSavedPosition(String storyId) {
    final ms = _box.get(_keyPrefix + storyId) as int?;
    return ms != null && ms > 0;
  }

  // ── Write ─────────────────────────────────────────────────────────────────

  /// Saves [position] for [storyId].
  /// Silently ignores zero — no point saving an unstarted position.
  Future<void> savePosition(String storyId, Duration position) async {
    if (position.inMilliseconds <= 0) return;
    await _box.put(_keyPrefix + storyId, position.inMilliseconds);
  }

  /// Clears the saved position — called when the story is completed.
  Future<void> clearPosition(String storyId) async {
    await _box.delete(_keyPrefix + storyId);
  }

  // ── Pruning ───────────────────────────────────────────────────────────────

  /// Deletes progress entries older than [keepDays].
  /// Story IDs contain the date string so we can parse them directly.
  Future<void> pruneOldProgress({int keepDays = 7}) async {
    final cutoff    = DateTime.now().subtract(Duration(days: keepDays));
    final toDelete  = <dynamic>[];

    for (final key in _box.keys) {
      final keyStr = key.toString();
      if (!keyStr.startsWith(_keyPrefix)) continue;

      // Key format: progress_{storyId}
      // storyId format: morning_2026-03-17 or remote_morning_2026-03-17
      // Extract the date portion — always last 10 chars: YYYY-MM-DD
      final storyId = keyStr.replaceFirst(_keyPrefix, '');
      if (storyId.length < 10) continue;

      final dateStr = storyId.substring(storyId.length - 10);
      final date    = DateTime.tryParse(dateStr);
      if (date != null && date.isBefore(cutoff)) {
        toDelete.add(key);
      }
    }

    if (toDelete.isNotEmpty) {
      await _box.deleteAll(toDelete);
    }
  }
}