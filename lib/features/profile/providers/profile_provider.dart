import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/profile_model.dart';
import '../repositories/profile_repository.dart';
import '../../../core/utils/logger.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

final profileProvider = StateNotifierProvider<ProfileNotifier, AsyncValue<ProfileModel?>>((ref) {
  return ProfileNotifier(ref.read(profileRepositoryProvider));
});

class ProfileNotifier extends StateNotifier<AsyncValue<ProfileModel?>> {
  final ProfileRepository _repository;

  ProfileNotifier(this._repository) : super(const AsyncValue.loading());

  Future<void> loadProfile(String userId) async {
    try {
      state = const AsyncValue.loading();
      final profile = await _repository.getProfile(userId);
      state = AsyncValue.data(profile);
    } catch (e, stackTrace) {
      Logger.error('Failed to load profile', e, stackTrace);
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> updateProfile(ProfileModel profile) async {
    try {
      final updatedProfile = await _repository.updateProfile(profile);
      state = AsyncValue.data(updatedProfile);
    } catch (e, stackTrace) {
      Logger.error('Failed to update profile', e, stackTrace);
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> uploadProfilePhoto(String userId, String filePath) async {
    try {
      final photoUrl = await _repository.uploadProfilePhoto(userId, filePath);
      if (state.hasValue && state.value != null) {
        final updatedProfile = state.value!.copyWith(photoUrl: photoUrl);
        state = AsyncValue.data(updatedProfile);
      }
    } catch (e, stackTrace) {
      Logger.error('Failed to upload profile photo', e, stackTrace);
      throw e;
    }
  }
}
