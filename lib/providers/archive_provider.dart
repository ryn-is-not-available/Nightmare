import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/remote/story_remote_repository.dart';
import '../models/story_model.dart';
import 'story_provider.dart';

// ── Archive state ─────────────────────────────────────────────────────────────

sealed class ArchiveState {
  const ArchiveState();
}

class ArchiveLoading extends ArchiveState {
  const ArchiveLoading();
}

class ArchiveLoaded extends ArchiveState {
  /// Each entry is one day — morning and night pair
  final List<({StoryModel morning, StoryModel night})> days;
  const ArchiveLoaded(this.days);
}

class ArchiveEmpty extends ArchiveState {
  const ArchiveEmpty();
}

class ArchiveError extends ArchiveState {
  final String message;
  const ArchiveError(this.message);
}

// ── Notifier ──────────────────────────────────────────────────────────────────

class ArchiveNotifier extends AsyncNotifier<ArchiveState> {
  late StoryRemoteRepository _remote;

  @override
  Future<ArchiveState> build() async {
    _remote = ref.read(storyRemoteRepositoryProvider);
    return _fetch();
  }

  Future<ArchiveState> _fetch() async {
    try {
      final days = await _remote.fetchArchiveStories(days: 6);
      if (days.isEmpty) return const ArchiveEmpty();
      return ArchiveLoaded(days);
    } catch (e) {
      return ArchiveError(e.toString());
    }
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await _fetch());
  }
}

// ── Provider ──────────────────────────────────────────────────────────────────

final archiveProvider =
    AsyncNotifierProvider<ArchiveNotifier, ArchiveState>(
  ArchiveNotifier.new,
);