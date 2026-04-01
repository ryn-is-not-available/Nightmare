import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/story_model.dart';

/// Fetches today's stories from Firestore.
///
/// Expected Firestore structure:
///
/// Collection : daily_stories
/// Document   : "2026-03-14"          ← today's date as document ID
///   fields:
///     morning: Map
///       id              : String
///       title           : String
///       subtitle        : String
///       teaser          : String
///       bodyText        : String
///       audioUrl        : String
///       readTimeMinutes : Number
///     night: Map         ← same shape as morning
///
/// The isMorningStory and date fields are injected here during parsing
/// so the Firestore document stays clean and doesn't repeat them.
class StoryRemoteRepository {
  StoryRemoteRepository({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const _collection = 'daily_stories';

  // ── Date key ──────────────────────────────────────────────────────────────

  static String get _todayKey => _dateKey(DateTime.now());

  // ── Public API ────────────────────────────────────────────────────────────

  /// Returns the morning and night stories for today.
  /// Null indicates the story hasn't dropped yet.
  Future<({StoryModel? morning, StoryModel? night})> fetchTodayStories() async {
    final date = _todayKey;

    try {
      final doc = await _db
          .collection(_collection)
          .doc(date)
          .get(const GetOptions(source: Source.serverAndCache));

      // ── Document missing ──────────────────────────────────────────────
      // If the document doesn't exist yet (e.g., at midnight before dawn drop),
      // we gracefully return nulls so the UI displays two Locked cards!
      if (!doc.exists || doc.data() == null) {
        return (morning: null, night: null);
      }

      final data = doc.data()!;

      // ── Parse whatever is available ─────────────────────────────────
      final morningMap = data['morning'];
      final nightMap   = data['night'];

      return (
        morning: morningMap != null 
            ? _parseStory(
                map:            morningMap as Map<String, dynamic>,
                date:           date,
                isMorningStory: true,
              )
            : null,
        night: nightMap != null 
            ? _parseStory(
                map:            nightMap as Map<String, dynamic>,
                date:           date,
                isMorningStory: false,
              )
            : null,
      );

    } on SocketException {
      rethrow;                         // Handled in notifier as noInternet
    } on StoryNotFoundException {
      rethrow;                         // Surfaced as notFound error type
    } on StoryFetchException {
      rethrow;                         // Surfaced as serverError type
    } on FirebaseException catch (e) {
      throw StoryFetchException(
        'Firestore error [${e.code}]: ${e.message ?? "unknown"}',
      );
    } catch (e) {
      throw StoryFetchException('Unexpected error: $e');
    }
  }

  // ── Parser ────────────────────────────────────────────────────────────────

  StoryModel _parseStory({
    required Map<String, dynamic> map,
    required String               date,
    required bool                 isMorningStory,
  }) {
    try {
      return StoryModel(
        id:              _str(map, 'id'),
        title:           _str(map, 'title'),
        subtitle:        _str(map, 'subtitle'),
        teaser:          _str(map, 'teaser'),
        bodyText:        _str(map, 'bodyText'),
        audioUrl:        _str(map, 'audioUrl'),
        isMorningStory:  isMorningStory,
        date:            date,
        readTimeMinutes: (map['readTimeMinutes'] as num?)?.toInt() ?? 5,
        author:          map['author'] as String? ?? 'Anonymous',
        isAudioDownloaded: false,
      );
    } catch (e) {
      final slot = isMorningStory ? 'morning' : 'night';
      throw StoryFetchException(
        "Failed to parse '$slot' story from document '$date': $e",
      );
    }
  }

  /// Safe string extractor — throws [StoryFetchException] on missing fields
  /// so every parsing error has a clear message instead of a null crash.
  String _str(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value == null) {
      throw StoryFetchException("Missing required field: '$key'");
    }
    return value.toString();
  }


  /// Fetches the last [days] days of stories excluding today.
  /// Returns a list of pairs sorted newest first.
  /// Documents that don't exist yet are silently skipped.
  Future<List<({StoryModel? morning, StoryModel? night})>> fetchArchiveStories({
    int days = 6,
  }) async {
    final results = <({StoryModel? morning, StoryModel? night})>[];

    for (int i = 1; i <= days; i++) {
      final date = _dateKey(DateTime.now().subtract(Duration(days: i)));

      try {
        final doc = await _db
            .collection(_collection)
            .doc(date)
            .get(const GetOptions(source: Source.serverAndCache));

        if (!doc.exists || doc.data() == null) continue;

        final data      = doc.data()!;
        final morningMap = data['morning'];
        final nightMap   = data['night'];

        // If BOTH are completely missing, skip the day. 
        if (morningMap == null && nightMap == null) continue;

        results.add((
          morning: morningMap != null 
              ? _parseStory(
                  map:            morningMap as Map<String, dynamic>,
                  date:           date,
                  isMorningStory: true,
                )
              : null,
          night: nightMap != null 
              ? _parseStory(
                  map:            nightMap as Map<String, dynamic>,
                  date:           date,
                  isMorningStory: false,
                )
              : null,
        ));
      } catch (_) {
        // Skip days with missing or malformed documents silently
        continue;
      }
    }

    return results;
  }

  /// Formats any DateTime into the YYYY-MM-DD document key
  static String _dateKey(DateTime dt) {
    return '${dt.year}-'
        '${dt.month.toString().padLeft(2, '0')}-'
        '${dt.day.toString().padLeft(2, '0')}';
  }
}

// ── Exceptions ────────────────────────────────────────────────────────────────

class StoryFetchException implements Exception {
  final String message;
  const StoryFetchException(this.message);

  @override
  String toString() => message;
}

class StoryNotFoundException implements Exception {
  final String message;
  const StoryNotFoundException(this.message);

  @override
  String toString() => message;
}