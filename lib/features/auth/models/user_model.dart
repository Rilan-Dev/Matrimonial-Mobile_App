import '../../profile/models/profile_model.dart';

class UserModel {
  final String id;
  final String email;
  final String? phone;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? userMetadata;

  const UserModel({
    required this.id,
    required this.email,
    this.phone,
    required this.createdAt,
    this.updatedAt,
    this.userMetadata,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      userMetadata: json['user_metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'phone': phone,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'user_metadata': userMetadata,
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? phone,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? userMetadata,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      userMetadata: userMetadata ?? this.userMetadata,
    );
  }
}

class MatchModel {
  final String id;
  final String profileAId;
  final String profileBId;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final ProfileModel? profileA;
  final ProfileModel? profileB;

  MatchModel({
    required this.id,
    required this.profileAId,
    required this.profileBId,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.profileA,
    this.profileB,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    return MatchModel(
      id: json['id'] as String,
      profileAId: json['profile_a'] as String,
      profileBId: json['profile_b'] as String,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      profileA: json['profile_a_data'] != null
          ? ProfileModel.fromJson(json['profile_a_data'] as Map<String, dynamic>)
          : null,
      profileB: json['profile_b_data'] != null
          ? ProfileModel.fromJson(json['profile_b_data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'profile_a': profileAId,
      'profile_b': profileBId,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class AuthState {
  final bool isLoading;
  final String? error;

  const AuthState({
    this.isLoading = false,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    String? error,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}
