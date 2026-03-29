import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:local_bus_finder/core/theme/app_colors.dart';
import 'package:local_bus_finder/core/theme/app_text_styles.dart';
import 'package:local_bus_finder/core/utils/app_logger.dart';
import 'package:local_bus_finder/features/search/providers/search_provider.dart';
import 'package:local_bus_finder/features/search/widgets/result_route_card.dart';

class SearchResultsScreen extends ConsumerWidget {
  const SearchResultsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchState = ref.watch(searchProvider);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        ),
        title: Column(
          children: [
            const Text(
              'Search Results',
              style: TextStyle(
                fontFamily: 'HindSiliguri',
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontSize: 18,
              ),
            ),
            if (searchState.lastFrom.isNotEmpty &&
                searchState.lastTo.isNotEmpty)
              Text(
                '${searchState.lastFrom} \u2192 ${searchState.lastTo}',
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.onSurfaceMid,
                  fontSize: 12,
                ),
              ),
          ],
        ),
        centerTitle: true,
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
        child: _buildBody(context, searchState),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SearchState searchState) {
    switch (searchState.status) {
      case SearchStatus.initial:
        return const SizedBox.shrink();

      case SearchStatus.loading:
        return _buildShimmerLoading();

      case SearchStatus.noResults:
        return _buildNoResults();

      case SearchStatus.error:
        return _buildError(searchState.errorMessage ?? 'An error occurred');

      case SearchStatus.success:
        return _buildResults(context, searchState);
    }
  }

  Widget _buildShimmerLoading() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Shimmer.fromColors(
            baseColor: AppColors.surface,
            highlightColor: AppColors.surfaceLight,
            child: Container(
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.route_outlined,
              size: 80,
              color: AppColors.onSurfaceMid.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 24),
            Text(
              'No Routes Found',
              style: AppTextStyles.heading2.copyWith(
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'We couldn\'t find any bus routes matching your search. Try different stops.',
              textAlign: TextAlign.center,
              style: AppTextStyles.body.copyWith(
                color: AppColors.onSurfaceMid,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Something Went Wrong',
              style: AppTextStyles.heading2.copyWith(
                color: AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.onSurfaceMid,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(BuildContext context, SearchState searchState) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: searchState.results.length,
      itemBuilder: (context, index) {
        final match = searchState.results[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ResultRouteCard(
            match: match,
            onTap: () {
              AppLogger.button('Route card tapped', screen: 'SearchResultsScreen', data: {
                'routeId': match.route.id,
                'busName': match.route.busName,
              });
              AppLogger.nav('Navigating to /route-detail/${match.route.id}');
              context.push('/route-detail/${match.route.id}');
            },
          ),
        );
      },
    );
  }
}
