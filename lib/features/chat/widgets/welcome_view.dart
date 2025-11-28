import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/providers/chat_provider.dart';
import '../../../core/utils/app_theme.dart';

class WelcomeView extends ConsumerWidget {
  const WelcomeView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final configState = ref.watch(configProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 32),

          // Logo & Welcome
          _buildHeader(context, isDark),
          const SizedBox(height: 16),

          // Connected Odoo Info
          if (configState.config != null) ...[
            _buildConnectedInfo(context, configState.config!.odooDb, isDark),
            const SizedBox(height: 24),
          ],

          // Suggestion Cards
          _buildSuggestions(context, ref, isDark),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isDark) {
    return Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.primary, AppColors.primaryDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withAlpha(76),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: const Icon(
            Icons.analytics_outlined,
            size: 32,
            color: Colors.white,
          ),
        ).animate().fadeIn(duration: 600.ms).scale(delay: 200.ms, duration: 400.ms),
        const SizedBox(height: 20),
        Text(
          'BI Agent',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
          textAlign: TextAlign.center,
        ).animate().fadeIn(delay: 300.ms, duration: 600.ms),
        const SizedBox(height: 6),
        Text(
          'Ask me anything about your Odoo ERP data',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isDark
                    ? AppColors.textSecondaryDark
                    : AppColors.textSecondaryLight,
              ),
          textAlign: TextAlign.center,
        ).animate().fadeIn(delay: 400.ms, duration: 600.ms),
      ],
    );
  }

  Widget _buildConnectedInfo(BuildContext context, String database, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.success.withAlpha(25),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.success.withAlpha(76)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.check_circle,
            color: AppColors.success,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            'Connected: $database',
            style: const TextStyle(
              color: AppColors.success,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 500.ms, duration: 600.ms);
  }

  Widget _buildSuggestions(BuildContext context, WidgetRef ref, bool isDark) {
    final suggestions = [
      SuggestionItem(
        icon: Icons.inventory_2_outlined,
        title: 'Inventory Analysis',
        query: 'Show me the current inventory levels for all products',
        color: AppColors.info,
      ),
      SuggestionItem(
        icon: Icons.trending_up,
        title: 'Sales Report',
        query: 'What were the total sales for this month?',
        color: AppColors.success,
      ),
      SuggestionItem(
        icon: Icons.people_outline,
        title: 'Customer Insights',
        query: 'Who are my top 10 customers by revenue?',
        color: AppColors.secondary,
      ),
      SuggestionItem(
        icon: Icons.receipt_long_outlined,
        title: 'Invoice Status',
        query: 'Show me all unpaid invoices',
        color: AppColors.warning,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Try asking:',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ).animate().fadeIn(delay: 600.ms),
        const SizedBox(height: 12),
        ...suggestions.asMap().entries.map((entry) {
          final index = entry.key;
          final suggestion = entry.value;
          return _buildSuggestionCard(context, ref, suggestion, isDark, index);
        }),
      ],
    );
  }

  Widget _buildSuggestionCard(
    BuildContext context,
    WidgetRef ref,
    SuggestionItem suggestion,
    bool isDark,
    int index,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: () {
            ref.read(chatProvider.notifier).sendMessageStream(suggestion.query);
          },
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark ? AppColors.borderDark : AppColors.borderLight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: suggestion.color.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    suggestion.icon,
                    color: suggestion.color,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        suggestion.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        suggestion.query,
                        style: TextStyle(
                          fontSize: 13,
                          color: isDark
                              ? AppColors.textSecondaryDark
                              : AppColors.textSecondaryLight,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  size: 14,
                  color: isDark
                      ? AppColors.textTertiaryDark
                      : AppColors.textTertiaryLight,
                ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: Duration(milliseconds: 700 + index * 80))
        .slideX(begin: 0.1, end: 0);
  }
}

class SuggestionItem {
  final IconData icon;
  final String title;
  final String query;
  final Color color;

  SuggestionItem({
    required this.icon,
    required this.title,
    required this.query,
    required this.color,
  });
}
