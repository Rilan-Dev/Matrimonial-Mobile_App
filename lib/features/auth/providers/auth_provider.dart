import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import '../../../core/utils/logger.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository();
});

final authStateProvider = StateNotifierProvider<AuthNotifier, AsyncValue<UserModel?>>((ref) {
  return AuthNotifier(ref.read(authRepositoryProvider));
});

class AuthNotifier extends StateNotifier<AsyncValue<UserModel?>> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AsyncValue.loading()) {
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final session = Supabase.instance.client.auth.currentSession;
      if (session?.user != null) {
        final user = UserModel(
          id: session!.user.id,
          email: session.user.email ?? '',
          phone: session.user.phone,
          createdAt: DateTime.parse(session.user.createdAt),
          updatedAt: session.user.updatedAt != null
              ? DateTime.parse(session.user.updatedAt!)
              : null,
          userMetadata: session.user.userMetadata,
        );
        state = AsyncValue.data(user);
      } else {
        state = const AsyncValue.data(null);
      }

      Supabase.instance.client.auth.onAuthStateChange.listen((data) {
        final session = data.session;
        if (session?.user != null) {
          final user = UserModel(
            id: session!.user.id,
            email: session.user.email ?? '',
            phone: session.user.phone,
            createdAt: DateTime.parse(session.user.createdAt),
            updatedAt: session.user.updatedAt != null
                ? DateTime.parse(session.user.updatedAt!)
                : null,
            userMetadata: session.user.userMetadata,
          );
          state = AsyncValue.data(user);
        } else {
          state = const AsyncValue.data(null);
        }
      });
    } catch (e, stackTrace) {
      Logger.error('Failed to initialize auth', e, stackTrace);
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> signInWithEmailPassword(String email, String password) async {
    try {
      state = const AsyncValue.loading();
      await _repository.signInWithEmailPassword(email, password);
    } catch (e, stackTrace) {
      Logger.error('Sign in failed', e, stackTrace);
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> signInWithPhonePassword(String phone, String password) async {
    try {
      state = const AsyncValue.loading();
      await _repository.signInWithPhonePassword(phone, password);
    } catch (e, stackTrace) {
      Logger.error('Sign in with phone failed', e, stackTrace);
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> signInWithOtp(String emailOrPhone) async {
    try {
      await _repository.signInWithOtp(emailOrPhone);
    } catch (e, stackTrace) {
      Logger.error('OTP sign in failed', e, stackTrace);
      throw e;
    }
  }

  Future<void> register(Map<String, dynamic> userData) async {
    try {
      state = const AsyncValue.loading();
      await _repository.register(userData);
    } catch (e, stackTrace) {
      Logger.error('Registration failed', e, stackTrace);
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> signOut() async {
    try {
      await _repository.signOut();
      state = const AsyncValue.data(null);
    } catch (e, stackTrace) {
      Logger.error('Sign out failed', e, stackTrace);
      state = AsyncValue.error(e, stackTrace);
    }
  }
}
