import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/profile_model.dart';
import '../../../core/config/app_config.dart';
import '../../../core/utils/logger.dart';

class ProfileRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<ProfileModel?> getProfile(String userId) async {
    try {
      final response = await _supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();

      return ProfileModel.fromJson(response);
    } catch (e) {
      Logger.error('Failed to get profile', e);
      if (e.toString().contains('PGRST116')) {
        return null; // Profile not found
      }
      throw Exception(e.toString());
    }
  }

  Future<ProfileModel> updateProfile(ProfileModel profile) async {
    try {
      final response = await _supabase
          .from('profiles')
          .update(profile.toJson())
          .eq('id', profile.id)
          .select()
          .single();

      return ProfileModel.fromJson(response);
    } catch (e) {
      Logger.error('Failed to update profile', e);
      throw Exception(e.toString());
    }
  }

  Future<String> uploadProfilePhoto(String userId, String filePath) async {
    try {
      final file = File(filePath);
      final fileExt = filePath.split('.').last;
      final fileName = '$userId.$fileExt';
      final storagePath = '${AppConfig.profilePhotoPath}/$fileName';

      await _supabase.storage
          .from(AppConfig.profilePhotoBucket)
          .upload(storagePath, file, fileOptions: const FileOptions(upsert: true));

      final publicUrl = _supabase.storage
          .from(AppConfig.profilePhotoBucket)
          .getPublicUrl(storagePath);

      // Update profile with new photo URL
      await _supabase
          .from('profiles')
          .update({'photo_url': publicUrl})
          .eq('id', userId);

      return publicUrl;
    } catch (e) {
      Logger.error('Failed to upload profile photo', e);
      throw Exception(e.toString());
    }
  }
}
