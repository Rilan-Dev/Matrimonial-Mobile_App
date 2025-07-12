import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../auth/models/user_model.dart';
import '../../models/profile_model.dart';
import '../../providers/profile_provider.dart';
import '../widgets/profile_form_field.dart';
import '../widgets/profile_photo_picker.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _fatherGuardianNameController = TextEditingController();
  final _bioController = TextEditingController();
  final _aboutMeController = TextEditingController();
  final _partnerPreferencesController = TextEditingController();
  final _locationController = TextEditingController();
  final _occupationController = TextEditingController();
  final _educationController = TextEditingController();
  final _interestsController = TextEditingController();
  final _stateController = TextEditingController();
  final _placeController = TextEditingController();

  String? _selectedGender;
  String? _selectedReligion;
  String? _selectedCaste;
  String? _selectedMotherTongue;
  String? _selectedMaritalStatus;
  String? _selectedBodyType;
  String? _selectedComplexion;
  String? _selectedDiet;
  String? _selectedSmoking;
  String? _selectedDrinking;
  String? _selectedFamilyType;
  String? _selectedFamilyStatus;
  String? _selectedFamilyValues;
  String? _selectedHeight;

  int? _age;

  File? _selectedImage;
  bool _isLoading = false;
  bool _isFormPopulated = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        final authState = ref.read(authStateProvider);
        if (authState.hasValue && authState.value != null) {
          ref.read(profileProvider.notifier).loadProfile(authState.value!.id);
        }
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _fatherGuardianNameController.dispose();
    _bioController.dispose();
    _aboutMeController.dispose();
    _partnerPreferencesController.dispose();
    _locationController.dispose();
    _occupationController.dispose();
    _educationController.dispose();
    _interestsController.dispose();
    _stateController.dispose();
    _placeController.dispose();
    super.dispose();
  }

  void _populateForm(ProfileModel profile) {
    if (_isFormPopulated) return; // Prevent multiple population

    _nameController.text = profile.name;
    _phoneController.text = profile.phone ?? '';
    _emailController.text = profile.email ?? '';
    _fatherGuardianNameController.text = profile.fatherGuardianName;
    _bioController.text = profile.bio ?? '';
    _aboutMeController.text = profile.aboutMe ?? '';
    _partnerPreferencesController.text = profile.partnerPreferences ?? '';
    _locationController.text = profile.location ?? '';
    _occupationController.text = profile.occupation ?? '';
    _educationController.text = profile.education ?? '';
    _interestsController.text = profile.interests?.join(', ') ?? '';
    _stateController.text = profile.state;
    _placeController.text = profile.place;

    setState(() {
      _selectedGender = profile.gender;
      _selectedReligion = profile.religion;
      _selectedCaste = profile.caste;
      _selectedMotherTongue = profile.motherTongue;
      _selectedMaritalStatus = profile.maritalStatus;
      _selectedBodyType = profile.bodyType;
      _selectedComplexion = profile.complexion;
      _selectedDiet = profile.diet;
      _selectedSmoking = profile.smoking;
      _selectedDrinking = profile.drinking;
      _selectedFamilyType = profile.familyType;
      _selectedFamilyStatus = profile.familyStatus;
      _selectedFamilyValues = profile.familyValues;
      _selectedHeight = profile.height;

      _age = profile.age;
      _isFormPopulated = true;
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authState = ref.read(authStateProvider);
      if (!authState.hasValue || authState.value == null) return;

      final userId = authState.value!.id;

      // Upload photo if selected
      String? photoUrl;
      if (_selectedImage != null) {
        photoUrl = await ref.read(profileRepositoryProvider)
            .uploadProfilePhoto(userId, _selectedImage!.path);
      }

      // Parse interests from comma-separated string
      List<String>? interests;
      if (_interestsController.text.trim().isNotEmpty) {
        interests = _interestsController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }

      final profile = ProfileModel(
        id: userId,
        userId: userId,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        age: _age ?? 0,
        fatherGuardianName: _fatherGuardianNameController.text.trim(),
        email: _emailController.text.trim().isEmpty ? null : _emailController.text.trim(),
        religion: _selectedReligion ?? '',
        caste: _selectedCaste ?? '',
        gender: _selectedGender ?? '',
        maritalStatus: _selectedMaritalStatus ?? '',
        state: _stateController.text.trim(),
        place: _placeController.text.trim(),
        photoUrl: photoUrl,
        bio: _bioController.text.trim().isEmpty ? null : _bioController.text.trim(),
        aboutMe: _aboutMeController.text.trim().isEmpty ? null : _aboutMeController.text.trim(),
        partnerPreferences: _partnerPreferencesController.text.trim().isEmpty ? null : _partnerPreferencesController.text.trim(),
        location: _locationController.text.trim().isEmpty ? null : _locationController.text.trim(),
        occupation: _occupationController.text.trim().isEmpty ? null : _occupationController.text.trim(),
        education: _educationController.text.trim().isEmpty ? null : _educationController.text.trim(),
        motherTongue: _selectedMotherTongue,
        height: _selectedHeight,
        bodyType: _selectedBodyType,
        complexion: _selectedComplexion,
        diet: _selectedDiet,
        smoking: _selectedSmoking,
        drinking: _selectedDrinking,
        interests: interests,
        familyType: _selectedFamilyType,
        familyStatus: _selectedFamilyStatus,
        familyValues: _selectedFamilyValues,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await ref.read(profileProvider.notifier).updateProfile(profile);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: AppTheme.successColor,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating profile: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          if (!_isLoading)
            TextButton(
              onPressed: _saveProfile,
              child: const Text('Save'),
            ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
      ),
      body: profileState.when(
        data: (profile) {
          if (profile != null && !_isFormPopulated) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _populateForm(profile);
            });
          }

          return Container(
            decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile Photo Section
                    Center(
                      child: ProfilePhotoPicker(
                        imageUrl: profile?.photoUrl,
                        selectedImage: _selectedImage,
                        onImagePick: _pickImage,
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Basic Information
                    _buildSectionTitle('Basic Information'),
                    const SizedBox(height: 16),

                    ProfileFormField(
                      controller: _nameController,
                      label: 'Full Name',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your full name';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    ProfileFormField(
                      controller: _fatherGuardianNameController,
                      label: 'Father/Guardian Name',
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter father/guardian name';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdownField(
                            'Gender',
                            _selectedGender,
                            ['Male', 'Female', 'Other'],
                                (value) => setState(() => _selectedGender = value),
                            isRequired: true,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildNumberField(
                            'Age',
                            _age,
                                (value) => setState(() => _age = value),
                            isRequired: true,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: ProfileFormField(
                            controller: _phoneController,
                            label: 'Phone Number',
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ProfileFormField(
                            controller: _emailController,
                            label: 'Email',
                            keyboardType: TextInputType.emailAddress,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Location Information
                    _buildSectionTitle('Location Information'),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: ProfileFormField(
                            controller: _stateController,
                            label: 'State',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your state';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: ProfileFormField(
                            controller: _placeController,
                            label: 'Place',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter your place';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    ProfileFormField(
                      controller: _locationController,
                      label: 'Current Location',
                    ),

                    const SizedBox(height: 32),

                    // Personal Details
                    _buildSectionTitle('Personal Details'),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdownField(
                            'Religion',
                            _selectedReligion,
                            ['Hindu', 'Muslim', 'Christian', 'Sikh', 'Buddhist', 'Jain', 'Other'],
                                (value) => setState(() => _selectedReligion = value),
                            isRequired: true,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildDropdownField(
                            'Caste',
                            _selectedCaste,
                            ['General', 'OBC', 'SC', 'ST', 'Other'],
                                (value) => setState(() => _selectedCaste = value),
                            isRequired: true,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdownField(
                            'Marital Status',
                            _selectedMaritalStatus,
                            ['Never Married', 'Divorced', 'Widowed', 'Separated'],
                                (value) => setState(() => _selectedMaritalStatus = value),
                            isRequired: true,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildDropdownField(
                            'Mother Tongue',
                            _selectedMotherTongue,
                            ['Hindi', 'English', 'Tamil', 'Telugu', 'Bengali', 'Marathi', 'Gujarati', 'Kannada', 'Malayalam', 'Punjabi', 'Other'],
                                (value) => setState(() => _selectedMotherTongue = value),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Physical Attributes
                    _buildSectionTitle('Physical Attributes'),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdownField(
                            'Height',
                            _selectedHeight,
                            ['4\'0" - 4\'5"', '4\'6" - 4\'11"', '5\'0" - 5\'5"', '5\'6" - 5\'11"', '6\'0" - 6\'5"', '6\'6" and above'],
                                (value) => setState(() => _selectedHeight = value),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildDropdownField(
                            'Body Type',
                            _selectedBodyType,
                            ['Slim', 'Average', 'Athletic', 'Heavy'],
                                (value) => setState(() => _selectedBodyType = value),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    _buildDropdownField(
                      'Complexion',
                      _selectedComplexion,
                      ['Very Fair', 'Fair', 'Wheatish', 'Dark', 'Very Dark'],
                          (value) => setState(() => _selectedComplexion = value),
                    ),

                    const SizedBox(height: 32),

                    // Career & Education
                    _buildSectionTitle('Career & Education'),
                    const SizedBox(height: 16),

                    ProfileFormField(
                      controller: _occupationController,
                      label: 'Occupation',
                    ),

                    const SizedBox(height: 16),

                    ProfileFormField(
                      controller: _educationController,
                      label: 'Education',
                    ),

                    const SizedBox(height: 32),

                    // Lifestyle
                    _buildSectionTitle('Lifestyle'),
                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdownField(
                            'Diet',
                            _selectedDiet,
                            ['Vegetarian', 'Non-Vegetarian', 'Vegan', 'Jain'],
                                (value) => setState(() => _selectedDiet = value),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildDropdownField(
                            'Smoking',
                            _selectedSmoking,
                            ['Never', 'Occasionally', 'Regularly'],
                                (value) => setState(() => _selectedSmoking = value),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    _buildDropdownField(
                      'Drinking',
                      _selectedDrinking,
                      ['Never', 'Occasionally', 'Socially', 'Regularly'],
                          (value) => setState(() => _selectedDrinking = value),
                    ),

                    const SizedBox(height: 32),

                    // About & Preferences
                    _buildSectionTitle('About & Preferences'),
                    const SizedBox(height: 16),

                    ProfileFormField(
                      controller: _bioController,
                      label: 'Bio',
                      maxLines: 3,
                    ),

                    const SizedBox(height: 16),

                    ProfileFormField(
                      controller: _aboutMeController,
                      label: 'About Me',
                      maxLines: 4,
                    ),

                    const SizedBox(height: 16),

                    ProfileFormField(
                      controller: _partnerPreferencesController,
                      label: 'Partner Preferences',
                      maxLines: 4,
                    ),

                    const SizedBox(height: 16),

                    ProfileFormField(
                      controller: _interestsController,
                      label: 'Interests & Hobbies (comma separated)',
                      maxLines: 2,
                      hintText: 'e.g., Reading, Traveling, Music, Sports',
                    ),

                    const SizedBox(height: 32),

                    // Family Details
                    _buildSectionTitle('Family Details'),
                    const SizedBox(height: 16),

                    _buildDropdownField(
                      'Family Type',
                      _selectedFamilyType,
                      ['Joint Family', 'Nuclear Family'],
                          (value) => setState(() => _selectedFamilyType = value),
                    ),

                    const SizedBox(height: 16),

                    _buildDropdownField(
                      'Family Status',
                      _selectedFamilyStatus,
                      ['Middle Class', 'Upper Middle Class', 'Rich', 'Affluent'],
                          (value) => setState(() => _selectedFamilyStatus = value),
                    ),

                    const SizedBox(height: 16),

                    _buildDropdownField(
                      'Family Values',
                      _selectedFamilyValues,
                      ['Traditional', 'Moderate', 'Liberal'],
                          (value) => setState(() => _selectedFamilyValues = value),
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          );
        },
        loading: () => Container(
          decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
          child: const Center(child: CircularProgressIndicator()),
        ),
        error: (error, _) => Container(
          decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
                const SizedBox(height: 16),
                Text('Error loading profile: $error'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    final authState = ref.read(authStateProvider);
                    if (authState.hasValue && authState.value != null) {
                      ref.read(profileProvider.notifier).loadProfile(authState.value!.id);
                    }
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTheme.headingSmall.copyWith(
        color: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildDropdownField(
      String label,
      String? value,
      List<String> items,
      ValueChanged<String?> onChanged, {
        bool isRequired = false,
      }) {
    // Ensure the value is in the items list or set to null
    final validValue = items.contains(value) ? value : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label + (isRequired ? ' *' : ''),
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: validValue,
          decoration: const InputDecoration(),
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
          validator: isRequired ? (value) {
            if (value == null || value.isEmpty) {
              return 'Please select $label';
            }
            return null;
          } : null,
        ),
      ],
    );
  }

  Widget _buildNumberField(
      String label,
      int? value,
      ValueChanged<int?> onChanged, {
        bool isRequired = false,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label + (isRequired ? ' *' : ''),
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          initialValue: value?.toString(),
          decoration: const InputDecoration(),
          keyboardType: TextInputType.number,
          onChanged: (val) {
            final intVal = int.tryParse(val);
            onChanged(intVal);
          },
          validator: isRequired ? (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter $label';
            }
            final intVal = int.tryParse(value);
            if (intVal == null) {
              return 'Please enter a valid number';
            }
            return null;
          } : null,
        ),
      ],
    );
  }
}
