import 'package:flutter/material.dart';
import 'package:local_bus_finder/core/theme/app_colors.dart';
import 'package:local_bus_finder/core/theme/app_text_styles.dart';
import 'package:local_bus_finder/core/utils/route_matcher.dart';

class DirectionToggle extends StatelessWidget {
  final Direction currentDirection;
  final ValueChanged<Direction> onChanged;

  const DirectionToggle({
    super.key,
    required this.currentDirection,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildTab(
            label: '\u2192 Forward',
            direction: Direction.forward,
          ),
          _buildTab(
            label: '\u2190 Return',
            direction: Direction.returning,
          ),
        ],
      ),
    );
  }

  Widget _buildTab({
    required String label,
    required Direction direction,
  }) {
    final isActive = currentDirection == direction;

    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(direction),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(
            child: Text(
              label,
              style: AppTextStyles.button.copyWith(
                color: isActive ? Colors.white : AppColors.onSurfaceMid,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
