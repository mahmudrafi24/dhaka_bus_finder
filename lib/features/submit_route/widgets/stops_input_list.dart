import 'package:flutter/material.dart';
import 'package:local_bus_finder/core/theme/app_colors.dart';
import 'package:local_bus_finder/core/theme/app_text_styles.dart';

class StopsInputList extends StatefulWidget {
  final List<String> stops;
  final VoidCallback onChanged;

  const StopsInputList({
    super.key,
    required this.stops,
    required this.onChanged,
  });

  @override
  State<StopsInputList> createState() => _StopsInputListState();
}

class _StopsInputListState extends State<StopsInputList> {
  late List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = widget.stops
        .map((stop) => TextEditingController(text: stop))
        .toList();
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addStop() {
    setState(() {
      widget.stops.add('');
      _controllers.add(TextEditingController());
    });
    widget.onChanged();
  }

  void _removeStop(int index) {
    if (widget.stops.length <= 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Minimum 2 stops are required'),
          backgroundColor: AppColors.error,
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }
    setState(() {
      widget.stops.removeAt(index);
      _controllers[index].dispose();
      _controllers.removeAt(index);
    });
    widget.onChanged();
  }

  void _onReorder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    setState(() {
      final stop = widget.stops.removeAt(oldIndex);
      widget.stops.insert(newIndex, stop);
      final controller = _controllers.removeAt(oldIndex);
      _controllers.insert(newIndex, controller);
    });
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header row
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              const Icon(
                Icons.route_rounded,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Route Stops',
                style: AppTextStyles.busName.copyWith(
                  color: AppColors.onSurface,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${widget.stops.length} stops',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Reorderable list of stops
        ReorderableListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: widget.stops.length,
          onReorder: _onReorder,
          proxyDecorator: (child, index, animation) {
            return Material(
              color: AppColors.surfaceLight,
              borderRadius: BorderRadius.circular(12),
              elevation: 8,
              shadowColor: Colors.black.withValues(alpha: 0.3),
              child: child,
            );
          },
          itemBuilder: (context, index) {
            final isFirst = index == 0;
            final isLast = index == widget.stops.length - 1;

            return Container(
              key: ValueKey('stop_$index\_${_controllers[index].hashCode}'),
              margin: const EdgeInsets.only(bottom: 8),
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: (isFirst || isLast)
                      ? AppColors.primary.withValues(alpha: 0.3)
                      : Colors.transparent,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  // Drag handle
                  ReorderableDragStartListener(
                    index: index,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 14,
                      ),
                      child: Icon(
                        Icons.drag_handle_rounded,
                        color: AppColors.onSurfaceMid.withValues(alpha: 0.6),
                        size: 22,
                      ),
                    ),
                  ),

                  // Stop number indicator
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: (isFirst || isLast)
                          ? AppColors.primary.withValues(alpha: 0.2)
                          : AppColors.surface,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${index + 1}',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: (isFirst || isLast)
                            ? AppColors.primary
                            : AppColors.onSurfaceMid,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),

                  // Stop name input
                  Expanded(
                    child: TextField(
                      controller: _controllers[index],
                      style: const TextStyle(
                        color: AppColors.onSurface,
                        fontFamily: 'HindSiliguri',
                        fontSize: 14,
                      ),
                      decoration: InputDecoration(
                        hintText: isFirst
                            ? 'Start point'
                            : isLast
                                ? 'End point'
                                : 'Stop name',
                        hintStyle: TextStyle(
                          color:
                              AppColors.onSurfaceMid.withValues(alpha: 0.6),
                          fontFamily: 'HindSiliguri',
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                        isDense: true,
                        filled: false,
                      ),
                      onChanged: (value) {
                        widget.stops[index] = value;
                        widget.onChanged();
                      },
                    ),
                  ),

                  // Label for first/last
                  if (isFirst || isLast)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isFirst ? 'START' : 'END',
                        style: AppTextStyles.label.copyWith(
                          fontSize: 9,
                          color: AppColors.primary,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  const SizedBox(width: 4),

                  // Delete button
                  IconButton(
                    onPressed: () => _removeStop(index),
                    icon: Icon(
                      Icons.remove_circle_outline,
                      color: widget.stops.length <= 2
                          ? AppColors.onSurfaceMid.withValues(alpha: 0.3)
                          : AppColors.error,
                      size: 22,
                    ),
                    splashRadius: 20,
                    tooltip: 'Remove stop',
                  ),
                ],
              ),
            );
          },
        ),

        const SizedBox(height: 12),

        // Add Stop button with dashed border style
        OutlinedButton.icon(
          onPressed: _addStop,
          icon: const Icon(
            Icons.add_rounded,
            color: AppColors.primary,
            size: 20,
          ),
          label: Text(
            'Add Stop',
            style: AppTextStyles.body.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
            side: const BorderSide(
              color: AppColors.primary,
              width: 1.5,
              style: BorderStyle.solid,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            backgroundColor: AppColors.primary.withValues(alpha: 0.05),
          ),
        ),
      ],
    );
  }
}