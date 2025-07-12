import 'package:equatable/equatable.dart';

class ProfileModel extends Equatable {
  final String id;
  final String? userId;
  final String name;
  final String? phone;
  final int age;
  final String fatherGuardianName;
  final String? email;
  final String religion;
  final String caste;
  final String gender;
  final String maritalStatus;
  final String state;
  final String place;
  final String? photoUrl;
  final String? bio;
  final String? aboutMe;
  final String? partnerPreferences;
  final String? location;
  final String? occupation;
  final String? education;
  final String? motherTongue;
  final String? height;
  final String? bodyType;
  final String? complexion;
  final String? diet;
  final String? smoking;
  final String? drinking;
  final List<String>? interests;
  final String? familyType;
  final String? familyStatus;
  final String? familyValues;
  final bool isActive;
  final bool isPremium;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ProfileModel({
    required this.id,
    this.userId,
    required this.name,
    this.phone,
    required this.age,
    required this.fatherGuardianName,
    this.email,
    required this.religion,
    required this.caste,
    required this.gender,
    required this.maritalStatus,
    required this.state,
    required this.place,
    this.photoUrl,
    this.bio,
    this.aboutMe,
    this.partnerPreferences,
    this.location,
    this.occupation,
    this.education,
    this.motherTongue,
    this.height,
    this.bodyType,
    this.complexion,
    this.diet,
    this.smoking,
    this.drinking,
    this.interests,
    this.familyType,
    this.familyStatus,
    this.familyValues,
    this.isActive = true,
    this.isPremium = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] as String? ?? '',
      userId: json['user_id'] as String?,
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String?,
      age: json['age'] as int? ?? 0,
      fatherGuardianName: json['father_guardian_name'] as String? ?? '',
      email: json['email'] as String?,
      religion: json['religion'] as String? ?? '',
      caste: json['caste'] as String? ?? '',
      gender: json['gender'] as String? ?? '',
      maritalStatus: json['marital_status'] as String? ?? '',
      state: json['state'] as String? ?? '',
      place: json['place'] as String? ?? '',
      photoUrl: json['photo_url'] as String?,
      bio: json['bio'] as String?,
      aboutMe: json['about_me'] as String?,
      partnerPreferences: json['partner_preferences'] as String?,
      location: json['location'] as String?,
      occupation: json['occupation'] as String?,
      education: json['education'] as String?,
      motherTongue: json['mother_tongue'] as String?,
      height: json['height'] as String?,
      bodyType: json['body_type'] as String?,
      complexion: json['complexion'] as String?,
      diet: json['diet'] as String?,
      smoking: json['smoking'] as String?,
      drinking: json['drinking'] as String?,
      interests: json['interests'] != null
          ? List<String>.from(json['interests'] as List)
          : null,
      familyType: json['family_type'] as String?,
      familyStatus: json['family_status'] as String?,
      familyValues: json['family_values'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      isPremium: json['is_premium'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'phone': phone,
      'age': age,
      'father_guardian_name': fatherGuardianName,
      'email': email,
      'religion': religion,
      'caste': caste,
      'gender': gender,
      'marital_status': maritalStatus,
      'state': state,
      'place': place,
      'photo_url': photoUrl,
      'bio': bio,
      'about_me': aboutMe,
      'partner_preferences': partnerPreferences,
      'location': location,
      'occupation': occupation,
      'education': education,
      'mother_tongue': motherTongue,
      'height': height,
      'body_type': bodyType,
      'complexion': complexion,
      'diet': diet,
      'smoking': smoking,
      'drinking': drinking,
      'interests': interests,
      'family_type': familyType,
      'family_status': familyStatus,
      'family_values': familyValues,
      'is_active': isActive,
      'is_premium': isPremium,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ProfileModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? phone,
    int? age,
    String? fatherGuardianName,
    String? email,
    String? religion,
    String? caste,
    String? gender,
    String? maritalStatus,
    String? state,
    String? place,
    String? photoUrl,
    String? bio,
    String? aboutMe,
    String? partnerPreferences,
    String? location,
    String? occupation,
    String? education,
    String? motherTongue,
    String? height,
    String? bodyType,
    String? complexion,
    String? diet,
    String? smoking,
    String? drinking,
    List<String>? interests,
    String? familyType,
    String? familyStatus,
    String? familyValues,
    bool? isActive,
    bool? isPremium,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      age: age ?? this.age,
      fatherGuardianName: fatherGuardianName ?? this.fatherGuardianName,
      email: email ?? this.email,
      religion: religion ?? this.religion,
      caste: caste ?? this.caste,
      gender: gender ?? this.gender,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      state: state ?? this.state,
      place: place ?? this.place,
      photoUrl: photoUrl ?? this.photoUrl,
      bio: bio ?? this.bio,
      aboutMe: aboutMe ?? this.aboutMe,
      partnerPreferences: partnerPreferences ?? this.partnerPreferences,
      location: location ?? this.location,
      occupation: occupation ?? this.occupation,
      education: education ?? this.education,
      motherTongue: motherTongue ?? this.motherTongue,
      height: height ?? this.height,
      bodyType: bodyType ?? this.bodyType,
      complexion: complexion ?? this.complexion,
      diet: diet ?? this.diet,
      smoking: smoking ?? this.smoking,
      drinking: drinking ?? this.drinking,
      interests: interests ?? this.interests,
      familyType: familyType ?? this.familyType,
      familyStatus: familyStatus ?? this.familyStatus,
      familyValues: familyValues ?? this.familyValues,
      isActive: isActive ?? this.isActive,
      isPremium: isPremium ?? this.isPremium,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    id, userId, name, phone, age, fatherGuardianName, email, religion, caste,
    gender, maritalStatus, state, place, photoUrl, bio, aboutMe, partnerPreferences,
    location, occupation, education, motherTongue, height, bodyType, complexion,
    diet, smoking, drinking, interests, familyType, familyStatus, familyValues,
    isActive, isPremium, createdAt, updatedAt
  ];

  @override
  String toString() {
    return 'ProfileModel(id: $id, name: $name, age: $age, gender: $gender)';
  }
}
