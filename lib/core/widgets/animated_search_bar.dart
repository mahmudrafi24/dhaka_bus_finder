import 'package:flutter/material.dart';
import 'package:local_bus_finder/core/theme/app_colors.dart';
import 'package:local_bus_finder/core/theme/app_text_styles.dart';

class AnimatedSearchBar extends StatefulWidget {
  final VoidCallback? onTap;
  final String hintText;
  final IconData icon;

  const AnimatedSearchBar({
    super.key,
    this.onTap,
    this.hintText = 'Search your destination...',
    this.icon = Icons.location_pin,
  });

  @override
  State<AnimatedSearchBar> createState() => _AnimatedSearchBarState();
}

class _AnimatedSearchBarState extends State<AnimatedSearchBar> {
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isFocused = true),
      onTapUp: (_) {
        setState(() => _isFocused = false);
        widget.onTap?.call();
      },
      onTapCancel: () => setState(() => _isFocused = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(16),
          boxShadow: _isFocused
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
          border: Border.all(
            color: _isFocused
                ? AppColors.primary.withValues(alpha: 0.5)
                : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: InkWell(
          onTap: widget.onTap,
          borderRadius: BorderRadius.circular(16),
          child: Row(
            children: [
              Icon(
                widget.icon,
                color: AppColors.primary,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.hintText,
                  style: AppTextStyles.body.copyWith(
                    color: AppColors.onSurfaceMid,
                  ),
                ),
              ),
              const Icon(
                Icons.search,
                color: AppColors.onSurfaceMid,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
