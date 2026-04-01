import 'package:hive_flutter/hive_flutter.dart';
import '../../models/story_model.dart';

/// Single source of truth for local story persistence.
/// All reads and writes go through this class — nothing touches
/// Hive directly from providers or UI.
class StoryLocalRepository {
  static const String _boxName = 'stories';

  Box<StoryModel> get _box => Hive.box<StoryModel>(_boxName);

  // ── Box lifecycle ──────────────────────────────────────────────────────

  /// Call once from main() after Hive.initFlutter().
  static Future<void> openBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<StoryModel>(_boxName);
    }
  }

  // ── Keys ───────────────────────────────────────────────────────────────

  static String _morningKey(String date) => 'morning_$date';
  static String _nightKey(String date)   => 'night_$date';

  static String get _todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  // ── Reads ──────────────────────────────────────────────────────────────

  StoryModel? loadMorningStory({String? date}) =>
      _box.get(_morningKey(date ?? _todayKey));

  StoryModel? loadNightStory({String? date}) =>
      _box.get(_nightKey(date ?? _todayKey));

  /// Returns both stories for today. 
  /// Only returns null if BOTH are missing (a true cache miss).
  ({StoryModel? morning, StoryModel? night})? loadTodayStories() {
    final morning = loadMorningStory();
    final night   = loadNightStory();
    
    // If both are missing, we have nothing. Hit the network.
    if (morning == null && night == null) return null;
    
    return (morning: morning, night: night);
  }

  bool hasTodayStories() => loadTodayStories() != null;

  // ── Writes ─────────────────────────────────────────────────────────────

  Future<void> saveMorningStory(StoryModel story, {String? date}) =>
      _box.put(_morningKey(date ?? _todayKey), story);

  Future<void> saveNightStory(StoryModel story, {String? date}) =>
      _box.put(_nightKey(date ?? _todayKey), story);

  // FIXED: Now accepts nullable stories and only saves what actually exists
  Future<void> saveTodayStories({
    StoryModel? morning,
    StoryModel? night,
  }) async {
    if (morning != null) {
      await saveMorningStory(morning);
    }
    if (night != null) {
      await saveNightStory(night);
    }
  }

  /// Update audio path after download (Step 3).
  Future<void> markAudioDownloaded(StoryModel story, String localPath) async {
    story.localAudioPath    = localPath;
    story.isAudioDownloaded = true;
    await story.save(); // HiveObject .save() writes in-place
  }

  // ── Cleanup ────────────────────────────────────────────────────────────

  /// Purge stories older than [keepDays] to avoid unbounded storage growth.
  Future<void> pruneOldStories({int keepDays = 7}) async {
    final cutoff = DateTime.now().subtract(Duration(days: keepDays));
    final keysToDelete = <dynamic>[];

    for (final key in _box.keys) {
      // Key format: "morning_2025-06-07" — parse the date segment
      final parts = key.toString().split('_');
      if (parts.length < 2) continue;
      final dateStr = parts.sublist(1).join('_'); // handles edge-case dashes
      final date = DateTime.tryParse(dateStr);
      if (date != null && date.isBefore(cutoff)) {
        keysToDelete.add(key);
      }
    }

    await _box.deleteAll(keysToDelete);
  }
  
  // ── Garbage collection helpers (used by DailyStoriesNotifier) ─────────────

  /// Returns every key currently in the box.
  Future<List<dynamic>> allKeys() async => _box.keys.toList();

  /// Deletes a list of keys in a single batch operation.
  Future<void> deleteKeys(List<dynamic> keys) => _box.deleteAll(keys);
}