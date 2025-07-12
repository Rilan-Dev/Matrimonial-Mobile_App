import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../profile/models/profile_model.dart';
import '../repositories/search_repository.dart';
import '../models/search_filters_model.dart';
import '../../../core/utils/logger.dart';

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository();
});

final searchProvider = StateNotifierProvider<SearchNotifier, AsyncValue<List<ProfileModel>>>((ref) {
  return SearchNotifier(ref.read(searchRepositoryProvider));
});

final searchFiltersProvider = StateNotifierProvider<SearchFiltersNotifier, SearchFiltersModel>((ref) {
  return SearchFiltersNotifier();
});

class SearchNotifier extends StateNotifier<AsyncValue<List<ProfileModel>>> {
  final SearchRepository _searchRepository;
  String _currentQuery = '';

  SearchNotifier(this._searchRepository) : super(const AsyncValue.data([]));

  Future<void> loadProfiles() async {
    state = const AsyncValue.loading();
    try {
      Logger.info('Loading profiles...');
      final profiles = await _searchRepository.getProfiles();
      Logger.info('Loaded ${profiles.length} profiles');
      state = AsyncValue.data(profiles);
    } catch (e, stackTrace) {
      Logger.error('Failed to load profiles', e);
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> searchProfiles(String query) async {
    _currentQuery = query;
    if (query.isEmpty) {
      await loadProfiles();
      return;
    }

    state = const AsyncValue.loading();
    try {
      Logger.info('Searching profiles with query: $query');
      final profiles = await _searchRepository.searchProfiles(query);
      Logger.info('Found ${profiles.length} profiles for query: $query');
      state = AsyncValue.data(profiles);
    } catch (e, stackTrace) {
      Logger.error('Failed to search profiles', e);
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> filterProfiles(SearchFiltersModel filters) async {
    state = const AsyncValue.loading();
    try {
      Logger.info('Filtering profiles with filters: $filters');
      final profiles = await _searchRepository.filterProfiles(filters);
      Logger.info('Found ${profiles.length} profiles with filters');
      state = AsyncValue.data(profiles);
    } catch (e, stackTrace) {
      Logger.error('Failed to filter profiles', e);
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> likeProfile(String profileId) async {
    try {
      Logger.info('Liking profile: $profileId');
      await _searchRepository.likeProfile(profileId);
      Logger.info('Profile liked successfully');
    } catch (e) {
      Logger.error('Failed to like profile', e);
      rethrow;
    }
  }

  void clearSearch() {
    _currentQuery = '';
    loadProfiles();
  }

  String get currentQuery => _currentQuery;
}

class SearchFiltersNotifier extends StateNotifier<SearchFiltersModel> {
  SearchFiltersNotifier() : super(const SearchFiltersModel());

  void updateAgeRange(int minAge, int maxAge) {
    state = state.copyWith(minAge: minAge, maxAge: maxAge);
  }

  void updateGender(String? gender) {
    state = state.copyWith(gender: gender);
  }

  void updateReligion(String? religion) {
    state = state.copyWith(religion: religion);
  }

  void updateLocation(String? location) {
    state = state.copyWith(location: location);
  }

  void updateMaritalStatus(String? maritalStatus) {
    state = state.copyWith(maritalStatus: maritalStatus);
  }

  void updateEducation(String? education) {
    state = state.copyWith(education: education);
  }

  void updateCaste(String? caste) {
    state = state.copyWith(caste: caste);
  }

  void updateMotherTongue(String? motherTongue) {
    state = state.copyWith(motherTongue: motherTongue);
  }

  void updateOccupation(String? occupation) {
    state = state.copyWith(occupation: occupation);
  }

  void clearFilters() {
    state = const SearchFiltersModel();
  }
}
