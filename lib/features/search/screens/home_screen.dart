import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_bus_finder/core/theme/app_colors.dart';
import 'package:local_bus_finder/core/theme/app_text_styles.dart';
import 'package:local_bus_finder/core/utils/app_logger.dart';
import 'package:local_bus_finder/features/auth/providers/auth_provider.dart';
import 'package:local_bus_finder/features/search/providers/search_provider.dart';
import 'package:local_bus_finder/features/search/widgets/stop_autocomplete.dart';
import 'package:local_bus_finder/models/app_user.dart';
import 'package:local_bus_finder/core/widgets/glass_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _fromStop;
  String? _toStop;
  bool _swapped = false;
  bool _isSearching = false;

  void _openStopPicker({required bool isFrom}) {
    AppLogger.button('Stop picker opened', screen: 'HomeScreen', data: {'isFrom': isFrom});
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StopAutocomplete(
        onSelected: (stop) {
          AppLogger.button('Stop selected', screen: 'HomeScreen', data: {
            'field': isFrom ? 'from' : 'to',
            'stop': stop,
          });
          setState(() {
            if (isFrom) {
              _fromStop = stop;
            } else {
              _toStop = stop;
            }
          });
          Navigator.of(context).pop();
        },
      ),
    );
  }

  void _swapStops() {
    AppLogger.button('Swap stops pressed', screen: 'HomeScreen', data: {
      'before': {'from': _fromStop, 'to': _toStop},
    });
    setState(() {
      _swapped = !_swapped;
      final temp = _fromStop;
      _fromStop = _toStop;
      _toStop = temp;
    });
  }

  Future<void> _performSearch() async {
    AppLogger.button('Find Routes pressed', screen: 'HomeScreen', data: {
      'from': _fromStop,
      'to': _toStop,
    });

    if (_fromStop == null || _toStop == null) {
      AppLogger.warning('Search blocked: missing stops', data: {
        'from': _fromStop,
        'to': _toStop,
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select both From and To stops'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_fromStop == _toStop) {
      AppLogger.warning('Search blocked: same from/to stop', data: {'stop': _fromStop});
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('From and To stops cannot be the same'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSearching = true);
    await ref
        .read(searchProvider.notifier)
        .search(from: _fromStop!, to: _toStop!);
    setState(() => _isSearching = false);

    if (mounted) {
      AppLogger.nav('Navigating to /search-results');
      context.push('/search-results');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);
    final user = authState.valueOrNull;
    final userProfile = user != null
        ? ref.watch(userProfileProvider(user.uid))
        : null;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Dhaka Bus Finder',
          style: TextStyle(
            fontFamily: 'HindSiliguri',
            fontWeight: FontWeight.w700,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/profile'),
            icon: const Icon(Icons.person_outline_rounded, color: Colors.white),
          ),
        ],
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.background,
              AppColors.surface,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                // Search card
                GlassCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      // From field
                      _buildStopSelector(
                        label: _fromStop ?? 'From location...',
                        isSelected: _fromStop != null,
                        icon: Icons.trip_origin,
                        iconColor: AppColors.primary,
                        onTap: () => _openStopPicker(isFrom: true),
                      ),
                      const SizedBox(height: 8),
                      // Swap button
                      Center(
                        child: GestureDetector(
                          onTap: _swapStops,
                          child: AnimatedRotation(
                            turns: _swapped ? 0.5 : 0.0,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: AppColors.surfaceLight,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.primary.withValues(alpha: 0.3),
                                ),
                              ),
                              child: const Icon(
                                Icons.swap_vert_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // To field
                      _buildStopSelector(
                        label: _toStop ?? 'To destination...',
                        isSelected: _toStop != null,
                        icon: Icons.location_on,
                        iconColor: AppColors.error,
                        onTap: () => _openStopPicker(isFrom: false),
                      ),
                      const SizedBox(height: 20),
                      // Search button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isSearching ? null : _performSearch,
                          icon: _isSearching
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.background,
                                  ),
                                )
                              : const Icon(Icons.search),
                          label: Text(
                            _isSearching ? 'Searching...' : 'Find Routes',
                            style: AppTextStyles.button.copyWith(
                              color: AppColors.background,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.background,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                // Recent searches
                _buildRecentSearches(userProfile?.valueOrNull),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStopSelector({
    required String label,
    required bool isSelected,
    required IconData icon,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? iconColor.withValues(alpha: 0.4)
                : Colors.transparent,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: isSelected
                    ? AppTextStyles.body.copyWith(color: AppColors.onSurface)
                    : AppTextStyles.body.copyWith(color: AppColors.onSurfaceMid),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.onSurfaceMid,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentSearches(AppUser? profile) {
    if (profile == null || profile.recentSearches.isEmpty) {
      return const SizedBox.shrink();
    }

    final recentSearches = profile.recentSearches.reversed.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Searches',
          style: AppTextStyles.heading2.copyWith(fontSize: 18),
        ),
        const SizedBox(height: 12),
        ...recentSearches.map(
          (search) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: GestureDetector(
              onTap: () {
                AppLogger.button('Recent search tapped', screen: 'HomeScreen', data: {
                  'from': search.from,
                  'to': search.to,
                });
                setState(() {
                  _fromStop = search.from;
                  _toStop = search.to;
                });
              },
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      color: AppColors.onSurfaceMid,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${search.from}  \u2192  ${search.to}',
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.onSurface,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(
                      Icons.north_east_rounded,
                      color: AppColors.primary,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
