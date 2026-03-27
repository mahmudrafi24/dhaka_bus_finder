import 'package:flutter/material.dart';
import 'package:local_bus_finder/core/theme/app_colors.dart';
import 'package:local_bus_finder/core/theme/app_text_styles.dart';

class StopTimeline extends StatelessWidget {
  final List<String> stops;
  final int? fromIndex;
  final int? toIndex;

  const StopTimeline({
    super.key,
    required this.stops,
    this.fromIndex,
    this.toIndex,
  });

  bool _isHighlighted(int index) {
    if (fromIndex == null || toIndex == null) return false;
    return index >= fromIndex! && index <= toIndex!;
  }

  bool _isEndpoint(int index) {
    return index == 0 || index == stops.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, animationValue, child) {
        final visibleCount = (stops.length * animationValue).ceil();
        return Column(
          children: List.generate(stops.length, (index) {
            final isVisible = index < visibleCount;
            final isFirst = index == 0;
            final isLast = index == stops.length - 1;
            final highlighted = _isHighlighted(index);
            final isEndpoint = _isEndpoint(index);
            final isFilled = isEndpoint || highlighted;

            return AnimatedOpacity(
              opacity: isVisible ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Timeline column
                    SizedBox(
                      width: 40,
                      child: Column(
                        children: [
                          // Dot
                          Container(
                            width: isFilled ? 16 : 12,
                            height: isFilled ? 16 : 12,
                            decoration: BoxDecoration(
                              color: isFilled
                                  ? AppColors.primary
                                  : Colors.transparent,
                              border: Border.all(
                                color: highlighted || isEndpoint
                                    ? AppColors.primary
                                    : AppColors.onSurfaceMid
                                        .withValues(alpha: 0.4),
                                width: 2,
                              ),
                              shape: BoxShape.circle,
                            ),
                          ),
                          // Connecting line
                          if (!isLast)
                            Expanded(
                              child: Container(
                                width: 2,
                                color: (highlighted &&
                                        index < (toIndex ?? stops.length))
                                    ? AppColors.primary
                                    : AppColors.onSurfaceMid
                                        .withValues(alpha: 0.2),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Stop info
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8, bottom: 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            // START / END label
                            if (isFirst)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 2),
                                child: Text(
                                  'START',
                                  style: AppTextStyles.label.copyWith(
                                    color: AppColors.primary,
                                    fontSize: 10,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                            if (isLast)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 2),
                                child: Text(
                                  'END',
                                  style: AppTextStyles.label.copyWith(
                                    color: AppColors.primary,
                                    fontSize: 10,
                                    letterSpacing: 1.5,
                                  ),
                                ),
                              ),
                            // Stop name
                            Text(
                              stops[index],
                              style: AppTextStyles.body.copyWith(
                                color: isFilled
                                    ? AppColors.onSurface
                                    : AppColors.onSurfaceMid,
                                fontWeight: isEndpoint
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                fontSize: isEndpoint ? 15 : 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
