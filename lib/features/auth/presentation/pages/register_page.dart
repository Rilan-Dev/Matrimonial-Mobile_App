import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/utils/extensions.dart';
import '../../providers/auth_provider.dart';
import '../../models/user_model.dart';
import '../widgets/auth_form_field.dart';
import '../widgets/gradient_button.dart';
import '../widgets/dropdown_field.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _pageController = PageController();
  
  // Controllers
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _fatherNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _casteController = TextEditingController();
  final _placeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  // Form state
  String? _selectedReligion;
  String? _selectedGender;
  String? _selectedMaritalStatus;
  String? _selectedState;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeToTerms = false;
  bool _isLoading = false;
  int _currentPage = 0;

  // Data
  final List<String> _religions = [
    'Hindu', 'Muslim', 'Christian', 'Sikh', 'Buddhist', 'Jain', 'Parsi', 'Jewish', 'Other'
  ];
  
  final List<String> _states = [
    'Andhra Pradesh', 'Arunachal Pradesh', 'Assam', 'Bihar', 'Chhattisgarh',
    'Goa', 'Gujarat', 'Haryana', 'Himachal Pradesh', 'Jharkhand', 'Karnataka',
    'Kerala', 'Madhya Pradesh', 'Maharashtra', 'Manipur', 'Meghalaya',
    'Mizoram', 'Nagaland', 'Odisha', 'Punjab', 'Rajasthan', 'Sikkim',
    'Tamil Nadu', 'Telangana', 'Tripura', 'Uttar Pradesh', 'Uttarakhand',
    'West Bengal', 'Delhi', 'Jammu and Kashmir', 'Ladakh'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _fatherNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _casteController.dispose();
    _placeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_agreeToTerms) {
      context.showSnackBar('Please agree to the terms and conditions', isError: true);
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      final userData = {
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim().normalizePhone,
        'password': _passwordController.text,
        'profile': {
          'name': _nameController.text.trim(),
          'age': int.parse(_ageController.text),
          'father_guardian_name': _fatherNameController.text.trim(),
          'email': _emailController.text.trim(),
          'phone': _phoneController.text.trim().normalizePhone,
          'religion': _selectedReligion!.toLowerCase(),
          'caste': _casteController.text.trim(),
          'gender': _selectedGender!.toLowerCase(),
          'marital_status': _selectedMaritalStatus!.toLowerCase(),
          'state': _selectedState!,
          'place': _placeController.text.trim(),
        },
      };
      
      await ref.read(authStateProvider.notifier).register(userData);
      
      if (mounted) {
        context.showSnackBar('Registration successful! Welcome!');
      }
    } catch (e) {
      if (mounted) {
        context.showSnackBar(e.toString(), isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<UserModel?>>(authStateProvider, (previous, next) {
      next.when(
        data: (user) {
          if (user != null) {
            context.go('/dashboard');
          }
        },
        loading: () {},
        error: (error, _) {
          context.showSnackBar(error.toString(), isError: true);
        },
      );
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(),
              
              // Progress Indicator
              _buildProgressIndicator(),
              
              // Form Pages
              Expanded(
                child: PageView(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  children: [
                    _buildPersonalInfoPage(),
                    _buildContactInfoPage(),
                    _buildLocationAndPasswordPage(),
                  ],
                ),
              ),
              
              // Navigation Buttons
              _buildNavigationButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.go('/login'),
            icon: const Icon(Icons.arrow_back, color: AppTheme.primaryColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Create Account',
                  style: AppTheme.headingMedium.copyWith(
                    color: AppTheme.primaryColor,
                  ),
                ),
                Text(
                  'Step ${_currentPage + 1} of 3',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: List.generate(3, (index) {
          return Expanded(
            child: Container(
              height: 4,
              margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
              decoration: BoxDecoration(
                color: index <= _currentPage 
                    ? AppTheme.primaryColor 
                    : AppTheme.dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildPersonalInfoPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Personal Information',
              style: AppTheme.headingSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            
            AuthFormField(
              controller: _nameController,
              label: 'Full Name',
              hint: 'Enter your full name',
              prefixIcon: Icons.person_outline,
              validator: Validators.name,
            ),
            
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: AuthFormField(
                    controller: _ageController,
                    label: 'Age',
                    hint: 'Enter your age',
                    prefixIcon: Icons.calendar_today_outlined,
                    keyboardType: TextInputType.number,
                    validator: Validators.age,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownField(
                    label: 'Gender',
                    hint: 'Select gender',
                    value: _selectedGender,
                    items: const ['Male', 'Female'],
                    onChanged: (value) => setState(() => _selectedGender = value),
                    validator: (value) => value == null ? 'Gender is required' : null,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            AuthFormField(
              controller: _fatherNameController,
              label: 'Father/Guardian Name',
              hint: 'Enter father or guardian name',
              prefixIcon: Icons.family_restroom_outlined,
              validator: (value) => Validators.required(value, 'Father/Guardian name'),
            ),
            
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: DropdownField(
                    label: 'Religion',
                    hint: 'Select religion',
                    value: _selectedReligion,
                    items: _religions,
                    onChanged: (value) => setState(() => _selectedReligion = value),
                    validator: (value) => value == null ? 'Religion is required' : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownField(
                    label: 'Marital Status',
                    hint: 'Select status',
                    value: _selectedMaritalStatus,
                    items: const ['Unmarried', 'Divorced', 'Widowed'],
                    onChanged: (value) => setState(() => _selectedMaritalStatus = value),
                    validator: (value) => value == null ? 'Marital status is required' : null,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            AuthFormField(
              controller: _casteController,
              label: 'Caste',
              hint: 'Enter your caste',
              prefixIcon: Icons.group_outlined,
              validator: (value) => Validators.required(value, 'Caste'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfoPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Contact Information',
            style: AppTheme.headingSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          
          AuthFormField(
            controller: _emailController,
            label: 'Email Address',
            hint: 'Enter your email address',
            prefixIcon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
            validator: Validators.email,
          ),
          
          const SizedBox(height: 16),
          
          AuthFormField(
            controller: _phoneController,
            label: 'Phone Number',
            hint: 'Enter your phone number',
            prefixIcon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: Validators.phone,
          ),
          
          const SizedBox(height: 24),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.primaryColor.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Your contact information will be kept private and only shared with premium members.',
                    style: AppTheme.bodySmall.copyWith(
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationAndPasswordPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Location & Security',
            style: AppTheme.headingSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          
          Row(
            children: [
              Expanded(
                child: DropdownField(
                  label: 'State',
                  hint: 'Select state',
                  value: _selectedState,
                  items: _states,
                  onChanged: (value) => setState(() => _selectedState = value),
                  validator: (value) => value == null ? 'State is required' : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: AuthFormField(
                  controller: _placeController,
                  label: 'City/Place',
                  hint: 'Enter your city',
                  prefixIcon: Icons.location_city_outlined,
                  validator: (value) => Validators.required(value, 'City/Place'),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          AuthFormField(
            controller: _passwordController,
            label: 'Password',
            hint: 'Create a strong password',
            prefixIcon: Icons.lock_outline,
            obscureText: _obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility : Icons.visibility_off,
                color: AppTheme.textSecondaryColor,
              ),
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
            ),
            validator: Validators.password,
          ),
          
          const SizedBox(height: 16),
          
          AuthFormField(
            controller: _confirmPasswordController,
            label: 'Confirm Password',
            hint: 'Re-enter your password',
            prefixIcon: Icons.lock_outline,
            obscureText: _obscureConfirmPassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscureConfirmPassword ? Icons.visibility : Icons.visibility_off,
                color: AppTheme.textSecondaryColor,
              ),
              onPressed: () {
                setState(() => _obscureConfirmPassword = !_obscureConfirmPassword);
              },
            ),
            validator: (value) => Validators.confirmPassword(value, _passwordController.text),
          ),
          
          const SizedBox(height: 24),
          
          // Terms and Conditions
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: _agreeToTerms,
                onChanged: (value) => setState(() => _agreeToTerms = value ?? false),
                activeColor: AppTheme.primaryColor,
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _agreeToTerms = !_agreeToTerms),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: RichText(
                      text: TextSpan(
                        style: AppTheme.bodySmall,
                        children: [
                          const TextSpan(text: 'I agree to the '),
                          TextSpan(
                            text: 'Terms & Conditions',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.primaryColor,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                          const TextSpan(text: ' and '),
                          TextSpan(
                            text: 'Privacy Policy',
                            style: AppTheme.bodySmall.copyWith(
                              color: AppTheme.primaryColor,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButtons() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          if (_currentPage > 0) ...[
            Expanded(
              child: OutlinedButton(
                onPressed: _previousPage,
                child: const Text('Previous'),
              ),
            ),
            const SizedBox(width: 16),
          ],
          Expanded(
            flex: _currentPage == 0 ? 1 : 1,
            child: GradientButton(
              onPressed: _isLoading ? null : (_currentPage == 2 ? _handleRegister : _nextPage),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      _currentPage == 2 ? 'Create Account' : 'Next',
                      style: AppTheme.labelLarge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
