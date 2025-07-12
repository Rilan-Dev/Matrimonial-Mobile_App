import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../auth/models/user_model.dart';
import '../../../profile/models/profile_model.dart';
import '../../providers/matches_provider.dart';
import '../widgets/match_card.dart';
import '../widgets/match_filters.dart';

class MatchesPage extends ConsumerStatefulWidget {
  const MatchesPage({super.key});

  @override
  ConsumerState<MatchesPage> createState() => _MatchesPageState();
}

class _MatchesPageState extends ConsumerState<MatchesPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Use Future.microtask to avoid ref disposal issues
    Future.microtask(() {
      if (mounted) {
        ref.read(matchesProvider.notifier).loadMatches();
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final matchesState = ref.watch(matchesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Matches'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => _showFilters(context),
            icon: const Icon(Icons.filter_list),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'New Matches'),
            Tab(text: 'Mutual'),
            Tab(text: 'Viewed'),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: TabBarView(
          controller: _tabController,
          children: [
            _buildMatchesList(matchesState, 'pending'),
            _buildMatchesList(matchesState, 'matched'),
            _buildMatchesList(matchesState, 'viewed'),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchesList(AsyncValue<List<MatchModel>> matchesState, String type) {
    return matchesState.when(
      data: (matches) {
        final filteredMatches = _filterMatchesByType(matches, type);

        if (filteredMatches.isEmpty) {
          return _buildEmptyState(type);
        }

        return RefreshIndicator(
          onRefresh: () async {
            if (mounted) {
              await ref.read(matchesProvider.notifier).loadMatches();
            }
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredMatches.length,
            itemBuilder: (context, index) {
              final match = filteredMatches[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: MatchCard(
                  match: match,
                  onLike: () => _handleLike(match),
                  onSkip: () => _handleSkip(match),
                  onViewProfile: () => _viewProfile(match),
                ),
              );
            },
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppTheme.errorColor),
            const SizedBox(height: 16),
            Text('Error loading matches: $error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                if (mounted) {
                  ref.read(matchesProvider.notifier).loadMatches();
                }
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  List<MatchModel> _filterMatchesByType(List<MatchModel> matches, String type) {
    switch (type) {
      case 'pending':
        return matches.where((m) => m.status == 'pending').toList();
      case 'matched':
        return matches.where((m) => m.status == 'matched').toList();
      case 'viewed':
        return matches.where((m) => m.status == 'viewed').toList();
      default:
        return matches;
    }
  }

  Widget _buildEmptyState(String type) {
    String message;
    IconData icon;

    switch (type) {
      case 'pending':
        message = 'No new matches found.\nTry updating your preferences.';
        icon = Icons.favorite_outline;
        break;
      case 'matched':
        message = 'No mutual matches yet.\nKeep browsing to find your perfect match!';
        icon = Icons.favorite;
        break;
      case 'viewed':
        message = 'No viewed profiles yet.\nStart exploring matches!';
        icon = Icons.visibility_outlined;
        break;
      default:
        message = 'No matches found.';
        icon = Icons.search;
    }

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 80,
            color: AppTheme.textSecondaryColor,
          ),
          const SizedBox(height: 24),
          Text(
            message,
            textAlign: TextAlign.center,
            style: AppTheme.bodyLarge.copyWith(
              color: AppTheme.textSecondaryColor,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              if (mounted) {
                ref.read(matchesProvider.notifier).loadMatches();
              }
            },
            child: const Text('Refresh Matches'),
          ),
        ],
      ),
    );
  }

  void _handleLike(MatchModel match) async {
    try {
      if (mounted) {
        await ref.read(matchesProvider.notifier).likeProfile(match.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Profile liked!'),
              backgroundColor: AppTheme.successColor,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _handleSkip(MatchModel match) async {
    try {
      if (mounted) {
        await ref.read(matchesProvider.notifier).skipProfile(match.id);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    }
  }

  void _viewProfile(MatchModel match) {
    final profile = _getProfileFromMatch(match);
    if (profile == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildProfileBottomSheet(profile),
    );
  }

  ProfileModel? _getProfileFromMatch(MatchModel match) {
    // Return the other person's profile (not the current user's)
    return match.profileB ?? match.profileA;
  }

  Widget _buildProfileBottomSheet(ProfileModel profile) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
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
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Profile Photo and Basic Info
                  Center(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 60,
                          backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                          backgroundImage: profile.photoUrl != null
                              ? NetworkImage(profile.photoUrl!)
                              : null,
                          child: profile.photoUrl == null
                              ? Text(
                            profile.name?.substring(0, 1).toUpperCase() ?? 'U',
                            style: AppTheme.headingLarge.copyWith(
                              color: AppTheme.primaryColor,
                            ),
                          )
                              : null,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          profile.name ?? 'Unknown',
                          style: AppTheme.headingMedium,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (profile.age != null) ...[
                              Text(
                                '${profile.age} years',
                                style: AppTheme.bodyMedium,
                              ),
                              if (profile.location != null) ...[
                                const Text(' • '),
                                Text(
                                  profile.location!,
                                  style: AppTheme.bodyMedium,
                                ),
                              ],
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Bio
                  if (profile.bio != null) ...[
                    _buildDetailSection('About', profile.bio!),
                    const SizedBox(height: 24),
                  ],

                  // Professional Info
                  if (profile.occupation != null || profile.education != null) ...[
                    _buildDetailSection(
                      'Professional',
                      '${profile.occupation ?? ''}\n${profile.education ?? ''}',
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Personal Details
                  _buildPersonalDetails(profile),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailSection(String title, String content) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.headingSmall.copyWith(
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          content,
          style: AppTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildPersonalDetails(ProfileModel profile) {
    final details = <String, String?>{
      'Religion': profile.religion,
      'Marital Status': profile.maritalStatus,
      'Height': profile.height != null ? '${profile.height} cm' : null,
      'Diet': profile.diet,
      'Smoking': profile.smoking,
      'Drinking': profile.drinking,
    };

    final nonNullDetails = details.entries
        .where((entry) => entry.value != null && entry.value!.isNotEmpty)
        .toList();

    if (nonNullDetails.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Personal Details',
          style: AppTheme.headingSmall.copyWith(
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 12),
        ...nonNullDetails.map((entry) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 120,
                child: Text(
                  '${entry.key}:',
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  entry.value!,
                  style: AppTheme.bodyMedium,
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  void _showFilters(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const MatchFiltersWidget(),
    );
  }
}
