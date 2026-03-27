import 'package:flutter/material.dart';
import 'package:local_bus_finder/core/theme/app_colors.dart';
import 'package:local_bus_finder/core/theme/app_text_styles.dart';
import 'package:local_bus_finder/core/utils/route_matcher.dart';

class ResultRouteCard extends StatefulWidget {
  final RouteMatch match;
  final VoidCallback onTap;

  const ResultRouteCard({
    super.key,
    required this.match,
    required this.onTap,
  });

  @override
  State<ResultRouteCard> createState() => _ResultRouteCardState();
}

class _ResultRouteCardState extends State<ResultRouteCard> {
  bool _expanded = false;

  Color get _directionColor => widget.match.direction == Direction.forward
      ? AppColors.forward
      : AppColors.returning;

  String get _directionLabel => widget.match.direction == Direction.forward
      ? '\u2192 Forward'
      : '\u2190 Return';

  List<String> get _allDisplayStops {
    final stops = widget.match.direction == Direction.forward
        ? widget.match.route.stops
        : widget.match.route.returnStops;
    return stops.sublist(widget.match.fromIndex, widget.match.toIndex + 1);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() => _expanded = !_expanded);
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.08),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Bus name + direction badge
              Row(
                children: [
                  Expanded(
                    child: Hero(
                      tag: 'bus_name_${widget.match.route.id}_${widget.match.direction.name}',
                      child: Material(
                        color: Colors.transparent,
                        child: Text(
                          widget.match.route.busName,
                          style: AppTextStyles.busName,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _directionColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _directionLabel,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: _directionColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // From → To
              Row(
                children: [
                  Flexible(
                    child: Text(
                      _allDisplayStops.first,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.onSurfaceMid,
                      size: 16,
                    ),
                  ),
                  Flexible(
                    child: Text(
                      _allDisplayStops.last,
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Stop count + expand hint
              Row(
                children: [
                  Text(
                    '${_allDisplayStops.length} stops',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.onSurfaceMid,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: AppColors.onSurfaceMid,
                    size: 20,
                  ),
                ],
              ),
              // Expandable stop timeline
              AnimatedSize(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                child: _expanded ? _buildStopTimeline() : const SizedBox.shrink(),
              ),
              // Tap to view route detail
              if (!_expanded) ...[
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: widget.onTap,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'View full route',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: AppColors.primary,
                        size: 12,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStopTimeline() {
    final stops = _allDisplayStops;
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        children: List.generate(stops.length, (index) {
          final isFirst = index == 0;
          final isLast = index == stops.length - 1;
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Timeline dots and line
                SizedBox(
                  width: 32,
                  child: Column(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: (isFirst || isLast)
                              ? AppColors.primary
                              : Colors.transparent,
                          border: Border.all(
                            color: AppColors.primary,
                            width: 2,
                          ),
                          shape: BoxShape.circle,
                        ),
                      ),
                      if (!isLast)
                        Expanded(
                          child: Container(
                            width: 2,
                            color: AppColors.primary.withValues(alpha: 0.3),
                          ),
                        ),
                    ],
                  ),
                ),
                // Stop name
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      stops[index],
                      style: AppTextStyles.body.copyWith(
                        color: (isFirst || isLast)
                            ? AppColors.onSurface
                            : AppColors.onSurfaceMid,
                        fontWeight: (isFirst || isLast)
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
