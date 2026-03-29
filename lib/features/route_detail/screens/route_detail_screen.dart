import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import 'package:local_bus_finder/core/theme/app_colors.dart';
import 'package:local_bus_finder/core/theme/app_text_styles.dart';
import 'package:local_bus_finder/core/utils/app_logger.dart';
import 'package:local_bus_finder/core/utils/route_matcher.dart';
import 'package:local_bus_finder/features/route_detail/widgets/direction_toggle.dart';
import 'package:local_bus_finder/features/route_detail/widgets/stop_timeline.dart';
import 'package:local_bus_finder/features/search/providers/search_provider.dart';
import 'package:local_bus_finder/models/bus_route.dart';

class RouteDetailScreen extends ConsumerStatefulWidget {
  final String routeId;

  const RouteDetailScreen({
    super.key,
    required this.routeId,
  });

  @override
  ConsumerState<RouteDetailScreen> createState() => _RouteDetailScreenState();
}

class _RouteDetailScreenState extends ConsumerState<RouteDetailScreen> {
  Direction _currentDirection = Direction.forward;
  BusRoute? _route;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    AppLogger.nav('RouteDetailScreen opened', data: {'routeId': widget.routeId});
    _fetchRoute();
  }

  Future<void> _fetchRoute() async {
    AppLogger.firebase('Fetching route detail', data: {'routeId': widget.routeId});
    try {
      final route = await ref
          .read(routeRepositoryProvider)
          .getRouteById(widget.routeId);
      if (mounted) {
        if (route != null) {
          AppLogger.firebase('Route detail loaded', data: {
            'routeId': widget.routeId,
            'busName': route.busName,
            'stopsCount': route.stops.length,
          });
        } else {
          AppLogger.warning('Route not found', data: {'routeId': widget.routeId});
        }
        setState(() {
          _route = route;
          _isLoading = false;
        });
      }
    } catch (e, st) {
      AppLogger.error('Route detail fetch FAILED', error: e, stackTrace: st, data: {'routeId': widget.routeId});
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  List<String> get _currentStops {
    if (_route == null) return [];
    return _currentDirection == Direction.forward
        ? _route!.stops
        : _route!.returnStops;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_rounded, color: Colors.white),
        ),
        title: _route != null
            ? Hero(
                tag: 'bus_name_${_route!.id}_${_currentDirection.name}',
                child: Material(
                  color: Colors.transparent,
                  child: Text(
                    _route!.busName,
                    style: const TextStyle(
                      fontFamily: 'HindSiliguri',
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontSize: 20,
                    ),
                  ),
                ),
              )
            : const Text(
                'Route Details',
                style: TextStyle(
                  fontFamily: 'HindSiliguri',
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                  fontSize: 20,
                ),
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
        child: SafeArea(
          child: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _buildShimmer();
    }

    if (_error != null) {
      return _buildError();
    }

    if (_route == null) {
      return _buildNotFound();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Route info header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _route!.busName,
                  style: AppTextStyles.heading2,
                ),
                if (_route!.busNameBn.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    _route!.busNameBn,
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.onSurfaceMid,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.trip_origin,
                      color: AppColors.primary,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _currentDirection == Direction.forward
                            ? _route!.startPoint
                            : _route!.returnStart,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: AppColors.error,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _currentDirection == Direction.forward
                            ? _route!.endPoint
                            : _route!.returnEnd,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${_currentStops.length} stops',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.onSurfaceMid,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Direction toggle
          DirectionToggle(
            currentDirection: _currentDirection,
            onChanged: (direction) {
              AppLogger.button('Direction toggled', screen: 'RouteDetailScreen', data: {
                'direction': direction.name,
                'busName': _route?.busName,
              });
              setState(() {
                _currentDirection = direction;
              });
            },
          ),
          const SizedBox(height: 24),
          // Stops heading
          Text(
            'All Stops',
            style: AppTextStyles.heading2.copyWith(fontSize: 18),
          ),
          const SizedBox(height: 16),
          // Stop timeline
          StopTimeline(
            stops: _currentStops,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildShimmer() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(
          8,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Shimmer.fromColors(
              baseColor: AppColors.surface,
              highlightColor: AppColors.surfaceLight,
              child: Container(
                height: index == 0 ? 120 : 40,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildError() {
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
              'Failed to load route',
              style: AppTextStyles.heading2,
            ),
            const SizedBox(height: 8),
            Text(
              _error ?? '',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                AppLogger.button('Retry pressed', screen: 'RouteDetailScreen', data: {'routeId': widget.routeId});
                setState(() {
                  _isLoading = true;
                  _error = null;
                });
                _fetchRoute();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotFound() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 64,
              color: AppColors.onSurfaceMid.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Route Not Found',
              style: AppTextStyles.heading2,
            ),
            const SizedBox(height: 8),
            Text(
              'This route may have been removed or is no longer available.',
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
}
