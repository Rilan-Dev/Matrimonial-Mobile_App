import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../models/user_model.dart';
import '../../../core/config/app_config.dart';
import '../../../core/utils/logger.dart';
import '../../../core/utils/extensions.dart';

class AuthRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> signInWithEmailPassword(String email, String password) async {
    try {
      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Login failed');
      }
    } catch (e) {
      Logger.error('Email sign in failed', e);
      throw _handleAuthError(e);
    }
  }

  Future<void> signInWithPhonePassword(String phone, String password) async {
    try {
      final normalizedPhone = phone.normalizePhone;
      final response = await _supabase.auth.signInWithPassword(
        phone: normalizedPhone,
        password: password,
      );

      if (response.user == null) {
        throw Exception('Login failed');
      }
    } catch (e) {
      Logger.error('Phone sign in failed', e);
      throw _handleAuthError(e);
    }
  }

  Future<void> signInWithOtp(String emailOrPhone) async {
    try {
      if (emailOrPhone.isValidEmail) {
        await _supabase.auth.signInWithOtp(email: emailOrPhone);
      } else {
        final normalizedPhone = emailOrPhone.normalizePhone;
        await _supabase.auth.signInWithOtp(phone: normalizedPhone);
      }
    } catch (e) {
      Logger.error('OTP sign in failed', e);
      throw _handleAuthError(e);
    }
  }

  Future<void> register(Map<String, dynamic> userData) async {
    try {
      final response = await http.post(
        Uri.parse('${AppConfig.baseApiUrl}/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(userData),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode != 200) {
        throw Exception(responseData['error'] ?? 'Registration failed');
      }

      if (userData['email'] != null) {
        await signInWithEmailPassword(userData['email'], userData['password']);
      } else if (userData['phone'] != null) {
        await signInWithPhonePassword(userData['phone'], userData['password']);
      }
    } catch (e) {
      Logger.error('Registration failed', e);
      throw _handleAuthError(e);
    }
  }

  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
    } catch (e) {
      Logger.error('Sign out failed', e);
      throw _handleAuthError(e);
    }
  }

  Exception _handleAuthError(dynamic error) {
    if (error is AuthException) {
      switch (error.message) {
        case 'Invalid login credentials':
          return Exception('Invalid email/phone or password');
        case 'Email not confirmed':
          return Exception('Please verify your email address');
        case 'Phone not confirmed':
          return Exception('Please verify your phone number');
        default:
          return Exception(error.message);
      }
    }

    if (error is PostgrestException) {
      return Exception('Database error: ${error.message}');
    }

    return Exception(error.toString());
  }
}
