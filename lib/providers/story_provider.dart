import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local/story_local_repository.dart';
import '../data/remote/story_remote_repository.dart';
import '../models/story_model.dart';

// ── Repository providers ──────────────────────────────────────────────────────

final storyRepositoryProvider = Provider<StoryLocalRepository>(
  (_) => StoryLocalRepository(),
);

final storyRemoteRepositoryProvider = Provider<StoryRemoteRepository>(
  (_) => StoryRemoteRepository(),
);

// ── UI state ──────────────────────────────────────────────────────────────────

sealed class DailyStoriesState {
  const DailyStoriesState();
}

class DailyStoriesLoading extends DailyStoriesState {
  const DailyStoriesLoading();
}

class DailyStoriesLoaded extends DailyStoriesState {
  final StoryModel? morning; // <-- Made nullable
  final StoryModel? night;   // <-- Made nullable
  final bool        fromCache;
  const DailyStoriesLoaded({
    this.morning,            // <-- Removed 'required'
    this.night,              // <-- Removed 'required'
    this.fromCache = false,
  });
}

class DailyStoriesError extends DailyStoriesState {
  final DailyStoriesErrorType type;
  final String                message;
  const DailyStoriesError({
    required this.type,
    required this.message,
  });
}

enum DailyStoriesErrorType {
  noInternet,
  serverError,
  parseError,
  notFound,    // ← today's Firestore document not published yet
  unknown,
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class DailyStoriesNotifier extends AsyncNotifier<DailyStoriesState> {
  late StoryLocalRepository  _local;
  late StoryRemoteRepository _remote;

  @override
  Future<DailyStoriesState> build() async {
    _local  = ref.read(storyRepositoryProvider);
    _remote = ref.read(storyRemoteRepositoryProvider);
    return _loadStories();
  }

  // ── Core flow ─────────────────────────────────────────────────────────────

  Future<DailyStoriesState> _loadStories() async {
    // ── 1. Cache hit — zero network ──────────────────────────────────────
    final cached = _local.loadTodayStories();
    if (cached != null) {
      return DailyStoriesLoaded(
        morning:   cached.morning,
        night:     cached.night,
        fromCache: true,
      );
    }

    // ── 2. Cache miss — hit the network ──────────────────────────────────
    try {
      final fetched = await _remote.fetchTodayStories();

      // ── 3. Persist to Hive ─────────────────────────────────────────────
      await _local.saveTodayStories(
        morning: fetched.morning,
        night:   fetched.night,
      );

      // ── 4. Garbage collect old stories ────────────────────────────────
      await _pruneStaleStories();

      return DailyStoriesLoaded(
        morning:   fetched.morning,
        night:     fetched.night,
        fromCache: false,
      );

    } on SocketException catch (_) {
      return const DailyStoriesError(
        type:    DailyStoriesErrorType.noInternet,
        message: 'No internet connection.\nConnect and tap Retry.',
      );
    } on StoryNotFoundException catch (e) {       // ← added from Step 5
      return DailyStoriesError(
        type:    DailyStoriesErrorType.notFound,
        message: e.message,
      );
    } on StoryFetchException catch (e) {
      return DailyStoriesError(
        type:    DailyStoriesErrorType.serverError,
        message: e.message,
      );
    } catch (e) {
      return DailyStoriesError(
        type:    DailyStoriesErrorType.unknown,
        message: 'Something went wrong.\n${e.toString()}',
      );
    }
  }

  // ── Garbage collector ─────────────────────────────────────────────────────

  Future<void> _pruneStaleStories() async {
    final today    = _todayKey;
    final toDelete = <dynamic>[];

    final keys = await _local.allKeys();
    for (final key in keys) {
      if (!key.toString().contains(today)) {
        toDelete.add(key);
      }
    }

    if (toDelete.isNotEmpty) {
      await _local.deleteKeys(toDelete);
    }
  }

  static String get _todayKey {
    final now = DateTime.now();
    return '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
  }

  // ── Public API ────────────────────────────────────────────────────────────

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await _loadStories());
  }
}

// ── Top-level provider ────────────────────────────────────────────────────────

final dailyStoriesProvider =
    AsyncNotifierProvider<DailyStoriesNotifier, DailyStoriesState>(
  DailyStoriesNotifier.new,
);

// ── Convenience slice providers ───────────────────────────────────────────────

final morningStoryProvider = Provider<StoryModel?>((ref) {
  final s = ref.watch(dailyStoriesProvider).valueOrNull;
  return s is DailyStoriesLoaded ? s.morning : null;
});

final nightStoryProvider = Provider<StoryModel?>((ref) {
  final s = ref.watch(dailyStoriesProvider).valueOrNull;
  return s is DailyStoriesLoaded ? s.night : null;
});