import 'package:equatable/equatable.dart';

class SearchFiltersModel extends Equatable {
  final int? minAge;
  final int? maxAge;
  final String? gender;
  final String? religion;
  final String? caste;
  final String? motherTongue;
  final String? maritalStatus;
  final String? location;
  final String? education;
  final String? occupation;
  final String? diet;
  final String? smoking;
  final String? drinking;
  final int? minHeight;
  final int? maxHeight;

  const SearchFiltersModel({
    this.minAge,
    this.maxAge,
    this.gender,
    this.religion,
    this.caste,
    this.motherTongue,
    this.maritalStatus,
    this.location,
    this.education,
    this.occupation,
    this.diet,
    this.smoking,
    this.drinking,
    this.minHeight,
    this.maxHeight,
  });

  bool get isEmpty {
    return minAge == null &&
        maxAge == null &&
        gender == null &&
        religion == null &&
        caste == null &&
        motherTongue == null &&
        maritalStatus == null &&
        location == null &&
        education == null &&
        occupation == null &&
        diet == null &&
        smoking == null &&
        drinking == null &&
        minHeight == null &&
        maxHeight == null;
  }

  bool get hasActiveFilters => !isEmpty;

  List<String> getActiveFilterChips() {
    final List<String> chips = [];

    if (minAge != null || maxAge != null) {
      if (minAge != null && maxAge != null) {
        chips.add('Age: $minAge-$maxAge');
      } else if (minAge != null) {
        chips.add('Age: $minAge+');
      } else if (maxAge != null) {
        chips.add('Age: up to $maxAge');
      }
    }

    if (gender != null) chips.add('Gender: $gender');
    if (religion != null) chips.add('Religion: $religion');
    if (caste != null) chips.add('Caste: $caste');
    if (motherTongue != null) chips.add('Mother Tongue: $motherTongue');
    if (maritalStatus != null) chips.add('Marital Status: $maritalStatus');
    if (location != null) chips.add('Location: $location');
    if (education != null) chips.add('Education: $education');
    if (occupation != null) chips.add('Occupation: $occupation');
    if (diet != null) chips.add('Diet: $diet');
    if (smoking != null) chips.add('Smoking: $smoking');
    if (drinking != null) chips.add('Drinking: $drinking');

    if (minHeight != null || maxHeight != null) {
      if (minHeight != null && maxHeight != null) {
        chips.add('Height: ${minHeight}cm-${maxHeight}cm');
      } else if (minHeight != null) {
        chips.add('Height: ${minHeight}cm+');
      } else if (maxHeight != null) {
        chips.add('Height: up to ${maxHeight}cm');
      }
    }

    return chips;
  }

  SearchFiltersModel copyWith({
    int? minAge,
    int? maxAge,
    String? gender,
    String? religion,
    String? caste,
    String? motherTongue,
    String? maritalStatus,
    String? location,
    String? education,
    String? occupation,
    String? diet,
    String? smoking,
    String? drinking,
    int? minHeight,
    int? maxHeight,
  }) {
    return SearchFiltersModel(
      minAge: minAge ?? this.minAge,
      maxAge: maxAge ?? this.maxAge,
      gender: gender ?? this.gender,
      religion: religion ?? this.religion,
      caste: caste ?? this.caste,
      motherTongue: motherTongue ?? this.motherTongue,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      location: location ?? this.location,
      education: education ?? this.education,
      occupation: occupation ?? this.occupation,
      diet: diet ?? this.diet,
      smoking: smoking ?? this.smoking,
      drinking: drinking ?? this.drinking,
      minHeight: minHeight ?? this.minHeight,
      maxHeight: maxHeight ?? this.maxHeight,
    );
  }

  SearchFiltersModel clear() {
    return const SearchFiltersModel();
  }

  @override
  List<Object?> get props => [
    minAge, maxAge, gender, religion, caste, motherTongue, maritalStatus,
    location, education, occupation, diet, smoking, drinking, minHeight, maxHeight
  ];

  @override
  String toString() {
    return 'SearchFiltersModel(minAge: $minAge, maxAge: $maxAge, gender: $gender, religion: $religion, location: $location)';
  }
}
