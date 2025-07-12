import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../providers/search_provider.dart';

class SearchFiltersWidget extends ConsumerStatefulWidget {
  const SearchFiltersWidget({super.key});

  @override
  ConsumerState<SearchFiltersWidget> createState() => _SearchFiltersWidgetState();
}

class _SearchFiltersWidgetState extends ConsumerState<SearchFiltersWidget> {
  late RangeValues _ageRange;
  String? _selectedGender;
  String? _selectedReligion;
  String? _selectedMaritalStatus;
  final _locationController = TextEditingController();
  final _educationController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final filters = ref.read(searchFiltersProvider);
    _ageRange = RangeValues(
      (filters.minAge ?? 18).toDouble(),
      (filters.maxAge ?? 60).toDouble(),
    );
    _selectedGender = filters.gender;
    _selectedReligion = filters.religion;
    _selectedMaritalStatus = filters.maritalStatus;
    _locationController.text = filters.location ?? '';
    _educationController.text = filters.education ?? '';
  }

  @override
  void dispose() {
    _locationController.dispose();
    _educationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Search Filters',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: _clearFilters,
                  child: const Text('Clear All'),
                ),
              ],
            ),
          ),

          const Divider(),

          // Filters Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Age Range
                  _buildSectionTitle('Age Range'),
                  const SizedBox(height: 16),
                  Text(
                    'Age: ${_ageRange.start.round()} - ${_ageRange.end.round()} years',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  RangeSlider(
                    values: _ageRange,
                    min: 18,
                    max: 80,
                    divisions: 62,
                    labels: RangeLabels(
                      _ageRange.start.round().toString(),
                      _ageRange.end.round().toString(),
                    ),
                    onChanged: (values) {
                      setState(() {
                        _ageRange = values;
                      });
                    },
                  ),

                  const SizedBox(height: 24),

                  // Gender
                  _buildSectionTitle('Gender'),
                  const SizedBox(height: 12),
                  _buildDropdownField(
                    'Select Gender',
                    _selectedGender,
                    ['Male', 'Female', 'Other'],
                        (value) => setState(() => _selectedGender = value),
                  ),

                  const SizedBox(height: 24),

                  // Religion
                  _buildSectionTitle('Religion'),
                  const SizedBox(height: 12),
                  _buildDropdownField(
                    'Select Religion',
                    _selectedReligion,
                    ['Hindu', 'Muslim', 'Christian', 'Sikh', 'Buddhist', 'Jain', 'Other'],
                        (value) => setState(() => _selectedReligion = value),
                  ),

                  const SizedBox(height: 24),

                  // Marital Status
                  _buildSectionTitle('Marital Status'),
                  const SizedBox(height: 12),
                  _buildDropdownField(
                    'Select Marital Status',
                    _selectedMaritalStatus,
                    ['Never Married', 'Divorced', 'Widowed', 'Separated'],
                        (value) => setState(() => _selectedMaritalStatus = value),
                  ),

                  const SizedBox(height: 24),

                  // Location
                  _buildSectionTitle('Location'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _locationController,
                    decoration: const InputDecoration(
                      hintText: 'Enter city or state',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Education
                  _buildSectionTitle('Education'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _educationController,
                    decoration: const InputDecoration(
                      hintText: 'Enter education qualification',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Apply Button
          Container(
            padding: const EdgeInsets.all(20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _applyFilters,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Apply Filters'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.pink,
      ),
    );
  }

  Widget _buildDropdownField(
      String hint,
      String? value,
      List<String> items,
      ValueChanged<String?> onChanged,
      ) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
      items: items.map((item) {
        return DropdownMenuItem(
          value: item,
          child: Text(item),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  void _applyFilters() {
    final filters = ref.read(searchFiltersProvider.notifier);

    filters.updateAgeRange(_ageRange.start.round(), _ageRange.end.round());
    filters.updateGender(_selectedGender);
    filters.updateReligion(_selectedReligion);
    filters.updateMaritalStatus(_selectedMaritalStatus);
    filters.updateLocation(_locationController.text.trim().isEmpty
        ? null : _locationController.text.trim());
    filters.updateEducation(_educationController.text.trim().isEmpty
        ? null : _educationController.text.trim());

    ref.read(searchProvider.notifier).filterProfiles(ref.read(searchFiltersProvider));

    Navigator.pop(context);
  }

  void _clearFilters() {
    setState(() {
      _ageRange = const RangeValues(18, 60);
      _selectedGender = null;
      _selectedReligion = null;
      _selectedMaritalStatus = null;
      _locationController.clear();
      _educationController.clear();
    });

    ref.read(searchFiltersProvider.notifier).clearFilters();
    ref.read(searchProvider.notifier).loadProfiles();

    Navigator.pop(context);
  }
}
