import 'package:supabase_flutter/supabase_flutter.dart';
import '../../profile/models/profile_model.dart';
import '../models/search_filters_model.dart';
import '../../../core/utils/logger.dart';

class SearchRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<ProfileModel>> getProfiles() async {
    try {
      final currentUserId = _supabase.auth.currentUser?.id;
      if (currentUserId == null) {
        throw Exception('User not authenticated');
      }

      // Get current user's profile ID to exclude from results
      final currentProfile = await _supabase
          .from('profiles')
          .select('id')
          .eq('user_id', currentUserId)
          .maybeSingle();

      final currentProfileId = currentProfile?['id'];

      var query = _supabase
          .from('profiles')
          .select('*')
          .eq('is_active', true);

      // Exclude current user's profile if it exists
      if (currentProfileId != null) {
        query = query.neq('id', currentProfileId);
      }

      final response = await query.order('created_at', ascending: false);

      return (response as List)
          .map((profile) => ProfileModel.fromJson(profile))
          .toList();
    } catch (e) {
      Logger.error('Failed to load profiles', e);
      throw Exception('Failed to load profiles: $e');
    }
  }

  Future<List<ProfileModel>> searchProfiles(String searchQuery) async {
    try {
      final currentUserId = _supabase.auth.currentUser?.id;
      if (currentUserId == null) {
        throw Exception('User not authenticated');
      }

      // Get current user's profile ID to exclude from results
      final currentProfile = await _supabase
          .from('profiles')
          .select('id')
          .eq('user_id', currentUserId)
          .maybeSingle();

      final currentProfileId = currentProfile?['id'];

      var query = _supabase
          .from('profiles')
          .select('*')
          .eq('is_active', true)
          .or('name.ilike.%$searchQuery%,location.ilike.%$searchQuery%,occupation.ilike.%$searchQuery%');

      // Exclude current user's profile if it exists
      if (currentProfileId != null) {
        query = query.neq('id', currentProfileId);
      }

      final response = await query.order('created_at', ascending: false);

      return (response as List)
          .map((profile) => ProfileModel.fromJson(profile))
          .toList();
    } catch (e) {
      Logger.error('Failed to search profiles', e);
      throw Exception('Failed to search profiles: $e');
    }
  }

  Future<List<ProfileModel>> filterProfiles(SearchFiltersModel filters) async {
    try {
      final currentUserId = _supabase.auth.currentUser?.id;
      if (currentUserId == null) {
        throw Exception('User not authenticated');
      }

      // Get current user's profile ID to exclude from results
      final currentProfile = await _supabase
          .from('profiles')
          .select('id')
          .eq('user_id', currentUserId)
          .maybeSingle();

      final currentProfileId = currentProfile?['id'];

      var query = _supabase
          .from('profiles')
          .select('*')
          .eq('is_active', true);

      // Exclude current user's profile if it exists
      if (currentProfileId != null) {
        query = query.neq('id', currentProfileId);
      }

      if (filters.minAge != null) {
        query = query.gte('age', filters.minAge!);
      }
      if (filters.maxAge != null) {
        query = query.lte('age', filters.maxAge!);
      }
      if (filters.gender != null) {
        query = query.eq('gender', filters.gender!);
      }
      if (filters.religion != null) {
        query = query.eq('religion', filters.religion!);
      }
      if (filters.location != null) {
        query = query.ilike('location', '%${filters.location}%');
      }
      if (filters.maritalStatus != null) {
        query = query.eq('marital_status', filters.maritalStatus!);
      }
      if (filters.education != null) {
        query = query.ilike('education', '%${filters.education}%');
      }
      if (filters.caste != null) {
        query = query.eq('caste', filters.caste!);
      }
      if (filters.motherTongue != null) {
        query = query.eq('mother_tongue', filters.motherTongue!);
      }
      if (filters.occupation != null) {
        query = query.ilike('occupation', '%${filters.occupation}%');
      }

      final response = await query.order('created_at', ascending: false);

      return (response as List)
          .map((profile) => ProfileModel.fromJson(profile))
          .toList();
    } catch (e) {
      Logger.error('Failed to filter profiles', e);
      throw Exception('Failed to filter profiles: $e');
    }
  }

  Future<void> likeProfile(String profileId) async {
    try {
      final currentUserId = _supabase.auth.currentUser?.id;
      if (currentUserId == null) {
        throw Exception('User not authenticated');
      }

      // Get current user's profile ID
      final currentProfile = await _supabase
          .from('profiles')
          .select('id')
          .eq('user_id', currentUserId)
          .single();

      final currentProfileId = currentProfile['id'];

      // Check if already liked
      final existingLike = await _supabase
          .from('matches')
          .select('id')
          .eq('profile_a', currentProfileId)
          .eq('profile_b', profileId)
          .maybeSingle();

      if (existingLike != null) {
        throw Exception('Profile already liked');
      }

      // Insert new like
      await _supabase.from('matches').insert({
        'profile_a': currentProfileId,
        'profile_b': profileId,
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });

      // Check for mutual match
      final mutualMatch = await _supabase
          .from('matches')
          .select('id')
          .eq('profile_a', profileId)
          .eq('profile_b', currentProfileId)
          .maybeSingle();

      if (mutualMatch != null) {
        // Update both matches to 'matched' status
        await _supabase
            .from('matches')
            .update({
          'status': 'matched',
          'updated_at': DateTime.now().toIso8601String(),
        })
            .eq('profile_a', currentProfileId)
            .eq('profile_b', profileId);

        await _supabase
            .from('matches')
            .update({
          'status': 'matched',
          'updated_at': DateTime.now().toIso8601String(),
        })
            .eq('profile_a', profileId)
            .eq('profile_b', currentProfileId);
      }
    } catch (e) {
      Logger.error('Failed to like profile', e);
      throw Exception('Failed to like profile: $e');
    }
  }
}
