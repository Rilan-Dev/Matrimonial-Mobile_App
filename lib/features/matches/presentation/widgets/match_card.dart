import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/models/user_model.dart';
import '../../../profile/models/profile_model.dart';

class MatchCard extends StatelessWidget {
  final MatchModel match;
  final VoidCallback onLike;
  final VoidCallback onSkip;
  final VoidCallback onViewProfile;

  const MatchCard({
    super.key,
    required this.match,
    required this.onLike,
    required this.onSkip,
    required this.onViewProfile,
  });

  @override
  Widget build(BuildContext context) {
    final profile = _getProfileFromMatch();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Image
          GestureDetector(
            onTap: onViewProfile,
            child: Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                color: AppTheme.primaryColor.withOpacity(0.1),
              ),
              child: profile?.photoUrl != null
                  ? ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                child: Image.network(
                  profile!.photoUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return _buildPlaceholder();
                  },
                ),
              )
                  : _buildPlaceholder(),
            ),
          ),

          // Profile Info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile?.name ?? 'Unknown',
                            style: AppTheme.headingSmall,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              if (profile?.age != null) ...[
                                Text(
                                  '${profile!.age} years',
                                  style: AppTheme.bodyMedium.copyWith(
                                    color: AppTheme.textSecondaryColor,
                                  ),
                                ),
                                if (profile?.location != null) ...[
                                  const Text(' • '),
                                  Text(
                                    profile!.location!,
                                    style: AppTheme.bodyMedium.copyWith(
                                      color: AppTheme.textSecondaryColor,
                                    ),
                                  ),
                                ],
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (profile?.isPremium == true)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.accentColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star,
                              size: 12,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Premium',
                              style: AppTheme.bodySmall.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 12),

                // Bio
                if (profile?.bio != null)
                  Text(
                    profile!.bio!,
                    style: AppTheme.bodyMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                const SizedBox(height: 16),

                // Quick Info
                if (profile?.occupation != null || profile?.education != null)
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      if (profile?.occupation != null)
                        _buildInfoChip(profile!.occupation!, Icons.work),
                      if (profile?.education != null)
                        _buildInfoChip(profile!.education!, Icons.school),
                    ],
                  ),

                const SizedBox(height: 16),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onSkip,
                        icon: const Icon(Icons.close, size: 18),
                        label: const Text('Skip'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.textSecondaryColor,
                          side: BorderSide(color: AppTheme.textSecondaryColor.withOpacity(0.3)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: onLike,
                        icon: const Icon(Icons.favorite, size: 18),
                        label: const Text('Like'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  ProfileModel? _getProfileFromMatch() {
    // Return the other person's profile (not the current user's)
    return match.profileB ?? match.profileA;
  }

  Widget _buildPlaceholder() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person,
            size: 64,
            color: AppTheme.primaryColor,
          ),
          SizedBox(height: 8),
          Text(
            'No Photo',
            style: TextStyle(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: AppTheme.primaryColor,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: AppTheme.bodySmall.copyWith(
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
