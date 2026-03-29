import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_bus_finder/core/theme/app_colors.dart';
import 'package:local_bus_finder/core/theme/app_text_styles.dart';
import 'package:local_bus_finder/core/utils/app_logger.dart';
import 'package:local_bus_finder/features/submit_route/providers/submit_provider.dart';
import 'package:local_bus_finder/features/submit_route/widgets/stops_input_list.dart';

class SubmitRouteScreen extends ConsumerStatefulWidget {
  const SubmitRouteScreen({super.key});

  @override
  ConsumerState<SubmitRouteScreen> createState() => _SubmitRouteScreenState();
}

class _SubmitRouteScreenState extends ConsumerState<SubmitRouteScreen> {
  int _currentStep = 0;

  final _busNameController = TextEditingController();
  final _busNameBnController = TextEditingController();
  final _busNameFormKey = GlobalKey<FormState>();

  final List<String> _stops = ['', ''];

  @override
  void dispose() {
    _busNameController.dispose();
    _busNameBnController.dispose();
    super.dispose();
  }

  void _onStepContinue() {
    AppLogger.button('Step Continue pressed', screen: 'SubmitRouteScreen', data: {'step': _currentStep});
    if (_currentStep == 0) {
      if (!_busNameFormKey.currentState!.validate()) {
        AppLogger.warning('Bus name validation failed');
        return;
      }
    }

    if (_currentStep == 1) {
      final validStops =
          _stops.where((s) => s.trim().isNotEmpty).toList();
      if (validStops.length < 2) {
        AppLogger.warning('Stops validation failed', data: {'validStopsCount': validStops.length});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enter at least 2 stops'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    }

    if (_currentStep < 2) {
      setState(() => _currentStep += 1);
      AppLogger.info('Moved to step $_currentStep');
    }
  }

  void _onStepCancel() {
    if (_currentStep > 0) {
      AppLogger.button('Step Back pressed', screen: 'SubmitRouteScreen', data: {'from': _currentStep, 'to': _currentStep - 1});
      setState(() => _currentStep -= 1);
    }
  }

  void _onStepTapped(int step) {
    if (step <= _currentStep) {
      AppLogger.button('Step tapped', screen: 'SubmitRouteScreen', data: {'from': _currentStep, 'to': step});
      setState(() => _currentStep = step);
    }
  }

  Future<void> _submitRoute() async {
    AppLogger.button('Submit Route pressed', screen: 'SubmitRouteScreen');
    final validStops =
        _stops.where((s) => s.trim().isNotEmpty).map((s) => s.trim()).toList();

    if (validStops.length < 2) {
      AppLogger.warning('Submit blocked: less than 2 valid stops');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter at least 2 valid stops'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    AppLogger.firebase('Submitting route', data: {
      'busName': _busNameController.text.trim(),
      'stops': validStops,
    });

    final success =
        await ref.read(submitRouteProvider.notifier).submitRoute(
              busName: _busNameController.text.trim(),
              stops: validStops,
            );

    if (!mounted) return;

    if (success) {
      AppLogger.info('Route submitted successfully, showing dialog');
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Column(
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 56,
              ),
              SizedBox(height: 16),
              Text(
                'Route Submitted!',
                style: TextStyle(
                  fontFamily: 'HindSiliguri',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
          content: const Text(
            'Your route has been submitted for review. It will appear in search results once approved by our team.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'HindSiliguri',
              fontSize: 14,
              color: AppColors.onSurfaceMid,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.pop();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.background,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Done',
                  style: TextStyle(
                    fontFamily: 'HindSiliguri',
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      AppLogger.error('Route submission failed on screen');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to submit route. Please try again.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final submitState = ref.watch(submitRouteProvider);
    final isLoading = submitState is AsyncLoading;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('Submit New Route'),
      ),
      body: Stepper(
        type: StepperType.vertical,
        currentStep: _currentStep,
        onStepContinue: _onStepContinue,
        onStepCancel: _onStepCancel,
        onStepTapped: _onStepTapped,
        connectorColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.primary;
          }
          return AppColors.surfaceLight;
        }),
        controlsBuilder: (context, details) {
          final isLastStep = _currentStep == 2;

          return Padding(
            padding: const EdgeInsets.only(top: 20),
            child: Row(
              children: [
                // Continue / Submit button
                Expanded(
                  child: ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : isLastStep
                            ? _submitRoute
                            : details.onStepContinue,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.background,
                      disabledBackgroundColor:
                          AppColors.primary.withValues(alpha: 0.4),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.background,
                            ),
                          )
                        : Text(
                            isLastStep ? 'Submit Route' : 'Continue',
                            style: const TextStyle(
                              fontFamily: 'HindSiliguri',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                // Cancel / Back button
                if (_currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: details.onStepCancel,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.onSurfaceMid,
                        side: const BorderSide(
                          color: AppColors.surfaceLight,
                          width: 1.5,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Back',
                        style: TextStyle(
                          fontFamily: 'HindSiliguri',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
        steps: [
          // Step 1: Bus Info
          Step(
            title: Text(
              'Bus Information',
              style: AppTextStyles.busName.copyWith(
                color: _currentStep >= 0
                    ? AppColors.onSurface
                    : AppColors.onSurfaceMid,
              ),
            ),
            subtitle: _currentStep > 0 && _busNameController.text.isNotEmpty
                ? Text(
                    _busNameController.text,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                    ),
                  )
                : null,
            isActive: _currentStep >= 0,
            state: _currentStep > 0 ? StepState.complete : StepState.indexed,
            content: Form(
              key: _busNameFormKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),
                  // Bus name (English)
                  Text(
                    'Bus Name (English)',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.onSurfaceMid,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _busNameController,
                    style: const TextStyle(
                      color: AppColors.onSurface,
                      fontFamily: 'HindSiliguri',
                    ),
                    decoration: InputDecoration(
                      hintText: 'e.g. Hanif Paribahan',
                      prefixIcon: const Icon(
                        Icons.directions_bus_rounded,
                        color: AppColors.onSurfaceMid,
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceLight,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Please enter the bus name';
                      }
                      if (value.trim().length < 3) {
                        return 'Bus name must be at least 3 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Bus name (Bengali - optional)
                  Text(
                    'Bus Name (Bengali) - Optional',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.onSurfaceMid,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _busNameBnController,
                    style: const TextStyle(
                      color: AppColors.onSurface,
                      fontFamily: 'HindSiliguri',
                    ),
                    decoration: InputDecoration(
                      hintText: 'e.g. হানিফ পরিবহন',
                      prefixIcon: const Icon(
                        Icons.translate_rounded,
                        color: AppColors.onSurfaceMid,
                      ),
                      filled: true,
                      fillColor: AppColors.surfaceLight,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Step 2: Stops
          Step(
            title: Text(
              'Route Stops',
              style: AppTextStyles.busName.copyWith(
                color: _currentStep >= 1
                    ? AppColors.onSurface
                    : AppColors.onSurfaceMid,
              ),
            ),
            subtitle: _currentStep > 1
                ? Text(
                    '${_stops.where((s) => s.trim().isNotEmpty).length} stops added',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.primary,
                    ),
                  )
                : null,
            isActive: _currentStep >= 1,
            state: _currentStep > 1 ? StepState.complete : StepState.indexed,
            content: Padding(
              padding: const EdgeInsets.only(top: 8),
              child: StopsInputList(
                stops: _stops,
                onChanged: () => setState(() {}),
              ),
            ),
          ),

          // Step 3: Review
          Step(
            title: Text(
              'Review & Submit',
              style: AppTextStyles.busName.copyWith(
                color: _currentStep >= 2
                    ? AppColors.onSurface
                    : AppColors.onSurfaceMid,
              ),
            ),
            isActive: _currentStep >= 2,
            state: _currentStep == 2 ? StepState.indexed : StepState.indexed,
            content: _buildReviewCard(),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard() {
    final validStops =
        _stops.where((s) => s.trim().isNotEmpty).map((s) => s.trim()).toList();
    final busName = _busNameController.text.trim();
    final busNameBn = _busNameBnController.text.trim();

    return Container(
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.surfaceLight,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Bus name header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.directions_bus_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        busName.isEmpty ? 'No bus name' : busName,
                        style: AppTextStyles.busName,
                      ),
                      if (busNameBn.isNotEmpty)
                        Text(
                          busNameBn,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.onSurfaceMid,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Stops list
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ROUTE STOPS',
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.onSurfaceMid,
                    fontSize: 11,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 12),
                if (validStops.isEmpty)
                  Text(
                    'No stops added yet',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.onSurfaceMid,
                    ),
                  )
                else
                  ...List.generate(validStops.length, (index) {
                    final isFirst = index == 0;
                    final isLast = index == validStops.length - 1;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Timeline indicator
                          Column(
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: (isFirst || isLast)
                                      ? AppColors.primary
                                      : AppColors.surfaceLight,
                                  shape: BoxShape.circle,
                                  border: (isFirst || isLast)
                                      ? null
                                      : Border.all(
                                          color: AppColors.primary
                                              .withValues(alpha: 0.4),
                                          width: 1.5,
                                        ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontFamily: 'HindSiliguri',
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: (isFirst || isLast)
                                        ? AppColors.background
                                        : AppColors.primary,
                                  ),
                                ),
                              ),
                              if (!isLast)
                                Container(
                                  width: 2,
                                  height: 20,
                                  color: AppColors.primary
                                      .withValues(alpha: 0.3),
                                ),
                            ],
                          ),
                          const SizedBox(width: 12),

                          // Stop name and label
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      validStops[index],
                                      style: AppTextStyles.body.copyWith(
                                        color: (isFirst || isLast)
                                            ? AppColors.primary
                                            : AppColors.onSurface,
                                        fontWeight: (isFirst || isLast)
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                  if (isFirst)
                                    _buildBadge('START'),
                                  if (isLast)
                                    _buildBadge('END'),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),

          // Summary footer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceLight.withValues(alpha: 0.5),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(16),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryItem(
                  Icons.pin_drop_outlined,
                  '${validStops.length}',
                  'Total Stops',
                ),
                Container(
                  width: 1,
                  height: 32,
                  color: AppColors.onSurfaceMid.withValues(alpha: 0.2),
                ),
                _buildSummaryItem(
                  Icons.play_arrow_rounded,
                  validStops.isNotEmpty ? validStops.first : '-',
                  'Start',
                ),
                Container(
                  width: 1,
                  height: 32,
                  color: AppColors.onSurfaceMid.withValues(alpha: 0.2),
                ),
                _buildSummaryItem(
                  Icons.stop_rounded,
                  validStops.length >= 2 ? validStops.last : '-',
                  'End',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: AppTextStyles.label.copyWith(
          fontSize: 9,
          color: AppColors.primary,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _buildSummaryItem(IconData icon, String value, String label) {
    return Flexible(
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary, size: 18),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.onSurfaceMid,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}
