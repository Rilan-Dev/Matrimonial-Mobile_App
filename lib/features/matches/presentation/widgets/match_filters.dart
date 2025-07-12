import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';

class MatchFiltersWidget extends ConsumerStatefulWidget {
  const MatchFiltersWidget({super.key});

  @override
  ConsumerState<MatchFiltersWidget> createState() => _MatchFiltersWidgetState();
}

class _MatchFiltersWidgetState extends ConsumerState<MatchFiltersWidget> {
  RangeValues _ageRange = const RangeValues(21, 35);
  RangeValues _heightRange = const RangeValues(150, 180);
  String? _selectedReligion;
  String? _selectedLocation;
  String? _selectedEducation;
  String? _selectedOccupation;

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
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Filters',
                  style: AppTheme.headingMedium,
                ),
                TextButton(
                  onPressed: _resetFilters,
                  child: const Text('Reset'),
                ),
              ],
            ),
          ),

          const Divider(),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Age Range
                  _buildSectionTitle('Age Range'),
                  const SizedBox(height: 8),
                  RangeSlider(
                    values: _ageRange,
                    min: 18,
                    max: 60,
                    divisions: 42,
                    labels: RangeLabels(
                      '${_ageRange.start.round()}',
                      '${_ageRange.end.round()}',
                    ),
                    onChanged: (values) {
                      setState(() => _ageRange = values);
                    },
                  ),
                  Text(
                    '${_ageRange.start.round()} - ${_ageRange.end.round()} years',
                    style: AppTheme.bodySmall,
                  ),

                  const SizedBox(height: 24),

                  // Height Range
                  _buildSectionTitle('Height Range'),
                  const SizedBox(height: 8),
                  RangeSlider(
                    values: _heightRange,
                    min: 140,
                    max: 200,
                    divisions: 60,
                    labels: RangeLabels(
                      '${_heightRange.start.round()} cm',
                      '${_heightRange.end.round()} cm',
                    ),
                    onChanged: (values) {
                      setState(() => _heightRange = values);
                    },
                  ),
                  Text(
                    '${_heightRange.start.round()} - ${_heightRange.end.round()} cm',
                    style: AppTheme.bodySmall,
                  ),

                  const SizedBox(height: 24),

                  // Religion
                  _buildDropdownFilter(
                    'Religion',
                    _selectedReligion,
                    ['Hindu', 'Muslim', 'Christian', 'Sikh', 'Buddhist', 'Jain', 'Other'],
                        (value) => setState(() => _selectedReligion = value),
                  ),

                  const SizedBox(height: 16),

                  // Location
                  _buildDropdownFilter(
                    'Location',
                    _selectedLocation,
                    ['Mumbai', 'Delhi', 'Bangalore', 'Chennai', 'Kolkata', 'Hyderabad', 'Pune', 'Ahmedabad'],
                        (value) => setState(() => _selectedLocation = value),
                  ),

                  const SizedBox(height: 16),

                  // Education
                  _buildDropdownFilter(
                    'Education',
                    _selectedEducation,
                    ['Graduate', 'Post Graduate', 'Doctorate', 'Diploma', 'Professional'],
                        (value) => setState(() => _selectedEducation = value),
                  ),

                  const SizedBox(height: 16),

                  // Occupation
                  _buildDropdownFilter(
                    'Occupation',
                    _selectedOccupation,
                    ['Software Engineer', 'Doctor', 'Teacher', 'Business', 'Government Job', 'Other'],
                        (value) => setState(() => _selectedOccupation = value),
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
      style: AppTheme.headingSmall.copyWith(
        color: AppTheme.primaryColor,
      ),
    );
  }

  Widget _buildDropdownFilter(
      String label,
      String? value,
      List<String> items,
      ValueChanged<String?> onChanged,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          decoration: const InputDecoration(),
          hint: Text('Select $label'),
          items: items.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }

  void _resetFilters() {
    setState(() {
      _ageRange = const RangeValues(21, 35);
      _heightRange = const RangeValues(150, 180);
      _selectedReligion = null;
      _selectedLocation = null;
      _selectedEducation = null;
      _selectedOccupation = null;
    });
  }

  void _applyFilters() {
    // Apply filters logic here
    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Filters applied successfully!'),
        backgroundColor: AppTheme.successColor,
      ),
    );
  }
}
