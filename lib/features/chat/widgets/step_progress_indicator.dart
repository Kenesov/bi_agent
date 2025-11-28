import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/utils/app_theme.dart';

/// Step Progress Indicator widget for SSE streaming
/// Collapsible - shows only current step by default, tap to expand
class StepProgressIndicator extends StatefulWidget {
  final String? currentStep;
  final String? stepMessage;
  final List<String> completedSteps;

  const StepProgressIndicator({
    super.key,
    this.currentStep,
    this.stepMessage,
    this.completedSteps = const [],
  });

  @override
  State<StepProgressIndicator> createState() => _StepProgressIndicatorState();
}

class _StepProgressIndicatorState extends State<StepProgressIndicator> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _isExpanded = !_isExpanded;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppColors.borderDark : AppColors.borderLight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header row with current step
              _buildHeader(isDark),

              // Expandable step list
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: _buildExpandedSteps(isDark),
                crossFadeState: _isExpanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 200),
              ),
            ],
          ),
        ),
      ).animate().fadeIn(duration: 200.ms),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Row(
      children: [
        // Spinner
        SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
        const SizedBox(width: 12),

        // Message
        Expanded(
          child: Text(
            widget.stepMessage ?? 'Processing...',
            style: TextStyle(
              fontSize: 14,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
            ),
          ),
        ),

        // Expand/collapse icon
        Icon(
          _isExpanded ? Icons.expand_less : Icons.expand_more,
          size: 20,
          color: isDark
              ? AppColors.textTertiaryDark
              : AppColors.textTertiaryLight,
        ),
      ],
    );
  }

  Widget _buildExpandedSteps(bool isDark) {
    final allSteps = ['supervisor', 'worker', 'formatting'];

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: allSteps.map((step) {
          final isCompleted = widget.completedSteps.contains(step);
          final isCurrent = widget.currentStep == step;
          final stepInfo = _getStepInfo(step);

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                // Status icon
                _buildStepIcon(isCompleted, isCurrent, isDark),
                const SizedBox(width: 10),

                // Step name
                Text(
                  stepInfo.name,
                  style: TextStyle(
                    fontSize: 13,
                    color: isCompleted
                        ? AppColors.success
                        : isCurrent
                            ? (isDark
                                ? AppColors.textPrimaryDark
                                : AppColors.textPrimaryLight)
                            : (isDark
                                ? AppColors.textTertiaryDark
                                : AppColors.textTertiaryLight),
                    fontWeight: isCurrent ? FontWeight.w500 : FontWeight.normal,
                  ),
                ),

                // Status text
                if (isCompleted) ...[
                  const SizedBox(width: 8),
                  Text(
                    'Done',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.success,
                    ),
                  ),
                ] else if (isCurrent) ...[
                  const SizedBox(width: 8),
                  Text(
                    'In progress...',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.textTertiaryDark
                          : AppColors.textTertiaryLight,
                    ),
                  ),
                ],
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStepIcon(bool isCompleted, bool isCurrent, bool isDark) {
    if (isCompleted) {
      return Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: AppColors.success,
          shape: BoxShape.circle,
        ),
        child: const Icon(
          Icons.check,
          size: 12,
          color: Colors.white,
        ),
      );
    } else if (isCurrent) {
      return SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
        ),
      );
    } else {
      return Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          border: Border.all(
            color: isDark ? AppColors.borderDark : AppColors.borderLight,
            width: 2,
          ),
          shape: BoxShape.circle,
        ),
      );
    }
  }

  _StepInfo _getStepInfo(String step) {
    switch (step) {
      case 'supervisor':
        return _StepInfo(name: 'Analyzing request');
      case 'worker':
        return _StepInfo(name: 'Processing data');
      case 'formatting':
        return _StepInfo(name: 'Formatting response');
      default:
        return _StepInfo(name: step);
    }
  }
}

class _StepInfo {
  final String name;

  _StepInfo({required this.name});
}
