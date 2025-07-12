import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/utils/logger.dart';
import '../../auth/models/user_model.dart';
import '../../profile/models/profile_model.dart';

final matchesRepositoryProvider = Provider<MatchesRepository>((ref) {
  return MatchesRepository();
});

class MatchesRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<MatchModel>> getMatches() async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Get current user's profile first
      final profileResponse = await _supabase
          .from('profiles')
          .select()
          .eq('id', currentUser.id)
          .single();

      final currentProfile = ProfileModel.fromJson(profileResponse);

      // Get potential matches (opposite gender, active profiles)
      final matchesResponse = await _supabase
          .from('profiles')
          .select()
          .eq('is_active', true)
          .neq('gender', currentProfile.gender as Object)
          .neq('id', currentUser.id)
          .order('created_at', ascending: false)
          .limit(50);

      final profiles = matchesResponse
          .map((json) => ProfileModel.fromJson(json))
          .toList();

      // Convert profiles to match models
      final matches = profiles.map((profile) {
        return MatchModel(
          id: profile.id,
          profileAId: currentUser.id,
          profileBId: profile.id,
          profileA: currentProfile,
          profileB: profile,
          status: 'pending',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      }).toList();

      Logger.info('Successfully fetched ${matches.length} matches');
      return matches;
    } catch (e, stackTrace) {
      Logger.error('Failed to get matches', e, stackTrace);
      throw Exception('Database error: $e');
    }
  }

  Future<void> likeProfile(String profileId) async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Insert or update match record
      await _supabase.from('matches').upsert({
        'profile_a': currentUser.id,
        'profile_b': profileId,
        'status': 'liked',
        'liked_by': currentUser.id,
        'updated_at': DateTime.now().toIso8601String(),
      });

      Logger.info('Successfully liked profile: $profileId');
    } catch (e, stackTrace) {
      Logger.error('Failed to like profile', e, stackTrace);
      throw Exception('Failed to like profile: $e');
    }
  }

  Future<void> skipProfile(String profileId) async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      // Insert or update match record
      await _supabase.from('matches').upsert({
        'profile_a': currentUser.id,
        'profile_b': profileId,
        'status': 'skipped',
        'updated_at': DateTime.now().toIso8601String(),
      });

      Logger.info('Successfully skipped profile: $profileId');
    } catch (e, stackTrace) {
      Logger.error('Failed to skip profile', e, stackTrace);
      throw Exception('Failed to skip profile: $e');
    }
  }

  Future<List<MatchModel>> getMutualMatches() async {
    try {
      final currentUser = _supabase.auth.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated');
      }

      final response = await _supabase
          .from('matches')
          .select('''
            *,
            profile_a_data:profiles!matches_profile_a_fkey(*),
            profile_b_data:profiles!matches_profile_b_fkey(*)
          ''')
          .eq('status', 'matched')
          .or('profile_a.eq.${currentUser.id},profile_b.eq.${currentUser.id}');

      final matches = response
          .map((json) => MatchModel.fromJson(json))
          .toList();

      Logger.info('Successfully fetched ${matches.length} mutual matches');
      return matches;
    } catch (e, stackTrace) {
      Logger.error('Failed to get mutual matches', e, stackTrace);
      throw Exception('Database error: $e');
    }
  }
}
