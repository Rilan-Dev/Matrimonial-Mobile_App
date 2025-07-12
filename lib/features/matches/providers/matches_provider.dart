import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/logger.dart';
import '../../auth/models/user_model.dart';
import '../repositories/matches_repository.dart';

final matchesProvider = StateNotifierProvider<MatchesNotifier, AsyncValue<List<MatchModel>>>((ref) {
  return MatchesNotifier(ref.read(matchesRepositoryProvider));
});

class MatchesNotifier extends StateNotifier<AsyncValue<List<MatchModel>>> {
  final MatchesRepository _repository;

  MatchesNotifier(this._repository) : super(const AsyncValue.loading());

  Future<void> loadMatches() async {
    try {
      state = const AsyncValue.loading();
      final matches = await _repository.getMatches();
      state = AsyncValue.data(matches);
    } catch (e, stackTrace) {
      Logger.error('Failed to load matches', e, stackTrace);
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> likeProfile(String profileId) async {
    try {
      await _repository.likeProfile(profileId);
      // Reload matches to update status
      await loadMatches();
    } catch (e, stackTrace) {
      Logger.error('Failed to like profile', e, stackTrace);
      rethrow;
    }
  }

  Future<void> skipProfile(String profileId) async {
    try {
      await _repository.skipProfile(profileId);
      // Remove from current list
      if (state.hasValue) {
        final updatedMatches = state.value!.where((m) => m.profileBId != profileId).toList();
        state = AsyncValue.data(updatedMatches);
      }
    } catch (e, stackTrace) {
      Logger.error('Failed to skip profile', e, stackTrace);
      rethrow;
    }
  }

  Future<void> loadMutualMatches() async {
    try {
      state = const AsyncValue.loading();
      final matches = await _repository.getMutualMatches();
      state = AsyncValue.data(matches);
    } catch (e, stackTrace) {
      Logger.error('Failed to load mutual matches', e, stackTrace);
      state = AsyncValue.error(e, stackTrace);
    }
  }
}
