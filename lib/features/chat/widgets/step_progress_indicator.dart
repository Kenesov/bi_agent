import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/utils/app_theme.dart';

/// Step Progress Indicator widget for SSE streaming
/// Shows the current processing step with animations
class StepProgressIndicator extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI Avatar
          _buildAvatar(),
          const SizedBox(width: 12),

          // Progress Container
          Flexible(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.assistantBubbleDark
                    : AppColors.assistantBubbleLight,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(4),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Current step with message
                  if (stepMessage != null) ...[
                    _buildCurrentStep(context, isDark),
                    if (_hasSteps) ...[
                      const SizedBox(height: 12),
                      _buildStepsList(context, isDark),
                    ],
                  ] else ...[
                    _buildLoadingDots(isDark),
                  ],
                ],
              ),
            ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.1, end: 0),
          ),
        ],
      ),
    );
  }

  bool get _hasSteps => completedSteps.isNotEmpty || currentStep != null;

  Widget _buildAvatar() {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.smart_toy_outlined,
        color: Colors.white,
        size: 20,
      ),
    )
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(duration: 1500.ms, color: Colors.white24);
  }

  Widget _buildCurrentStep(BuildContext context, bool isDark) {
    return Row(
      children: [
        // Animated spinner
        SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            stepMessage ?? 'Processing...',
            style: TextStyle(
              fontSize: 14,
              color: isDark
                  ? AppColors.textPrimaryDark
                  : AppColors.textPrimaryLight,
              fontWeight: FontWeight.w500,
            ),
          ).animate().fadeIn(duration: 200.ms),
        ),
      ],
    );
  }

  Widget _buildStepsList(BuildContext context, bool isDark) {
    final allSteps = ['supervisor', 'worker', 'formatting'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: allSteps.asMap().entries.map((entry) {
        final index = entry.key;
        final step = entry.value;
        final isCompleted = completedSteps.contains(step);
        final isCurrent = currentStep == step;
        final isPending = !isCompleted && !isCurrent;

        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: _buildStepItem(
            context,
            step: step,
            isCompleted: isCompleted,
            isCurrent: isCurrent,
            isPending: isPending,
            isDark: isDark,
            index: index,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStepItem(
    BuildContext context, {
    required String step,
    required bool isCompleted,
    required bool isCurrent,
    required bool isPending,
    required bool isDark,
    required int index,
  }) {
    final stepInfo = _getStepInfo(step);

    return Row(
      children: [
        // Status icon
        _buildStepIcon(
          isCompleted: isCompleted,
          isCurrent: isCurrent,
          isDark: isDark,
        ),
        const SizedBox(width: 10),
        // Step icon
        Icon(
          stepInfo.icon,
          size: 16,
          color: _getStepColor(isCompleted, isCurrent, isPending, isDark),
        ),
        const SizedBox(width: 8),
        // Step name
        Text(
          stepInfo.name,
          style: TextStyle(
            fontSize: 13,
            color: _getStepColor(isCompleted, isCurrent, isPending, isDark),
            fontWeight: isCurrent ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: index * 100), duration: 200.ms)
        .slideX(begin: -0.05, end: 0);
  }

  Widget _buildStepIcon({
    required bool isCompleted,
    required bool isCurrent,
    required bool isDark,
  }) {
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
      ).animate().scale(duration: 200.ms, curve: Curves.elasticOut);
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

  Color _getStepColor(
    bool isCompleted,
    bool isCurrent,
    bool isPending,
    bool isDark,
  ) {
    if (isCompleted) {
      return AppColors.success;
    } else if (isCurrent) {
      return isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
    } else {
      return isDark ? AppColors.textTertiaryDark : AppColors.textTertiaryLight;
    }
  }

  Widget _buildLoadingDots(bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildDot(0, isDark),
        const SizedBox(width: 4),
        _buildDot(1, isDark),
        const SizedBox(width: 4),
        _buildDot(2, isDark),
      ],
    );
  }

  Widget _buildDot(int index, bool isDark) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.textSecondaryDark
            : AppColors.textSecondaryLight,
        shape: BoxShape.circle,
      ),
    )
        .animate(onPlay: (controller) => controller.repeat())
        .fadeIn(
          delay: Duration(milliseconds: index * 150),
          duration: 400.ms,
        )
        .fadeOut(
          delay: Duration(milliseconds: 400 + index * 150),
          duration: 400.ms,
        )
        .slideY(
          begin: 0,
          end: -0.3,
          delay: Duration(milliseconds: index * 150),
          duration: 300.ms,
        )
        .then()
        .slideY(
          begin: -0.3,
          end: 0,
          duration: 300.ms,
        );
  }

  _StepInfo _getStepInfo(String step) {
    switch (step) {
      case 'supervisor':
        return _StepInfo(
          name: 'Analyzing',
          icon: Icons.psychology_outlined,
        );
      case 'worker':
        return _StepInfo(
          name: 'Processing',
          icon: Icons.analytics_outlined,
        );
      case 'formatting':
        return _StepInfo(
          name: 'Formatting',
          icon: Icons.format_align_left_outlined,
        );
      default:
        return _StepInfo(
          name: step,
          icon: Icons.circle_outlined,
        );
    }
  }
}

class _StepInfo {
  final String name;
  final IconData icon;

  _StepInfo({required this.name, required this.icon});
}
