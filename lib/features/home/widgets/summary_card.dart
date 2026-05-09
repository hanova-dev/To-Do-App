// lib/features/home/widgets/summary_card.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/task_model.dart';

/// Dark frosted-glass summary card with gold progress bar.
class SummaryCard extends StatelessWidget {
  final List<TaskModel> todayTasks;

  const SummaryCard({super.key, required this.todayTasks});

  @override
  Widget build(BuildContext context) {
    final total = todayTasks.length;
    final done = todayTasks.where((t) => t.isCompleted).length;
    final progress = total == 0 ? 0.0 : done / total;
    final greeting = TaskDateUtils.greeting();

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSizes.radiusXl),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(AppSizes.lg),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.navyElevated.withValues(alpha: 0.9),
                AppColors.navyLight.withValues(alpha: 0.9),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AppSizes.radiusXl),
            border: Border.all(color: AppColors.glassBorder, width: 1),
            boxShadow: [
              BoxShadow(
                color: AppColors.gold.withValues(alpha: 0.08),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting + date row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$greeting ✨',
                    style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.gold.withValues(alpha: 0.8)),
                  ),
                  Text(
                    TaskDateUtils.formatDate(DateTime.now()),
                    style: AppTextStyles.caption,
                  ),
                ],
              ).animate().fadeIn(duration: 400.ms),
              const SizedBox(height: AppSizes.sm),

              // Summary headline
              Text(
                total == 0
                    ? 'No tasks for today'
                    : done == total
                        ? 'All done today! 🎉'
                        : '$done of $total tasks done',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppColors.softWhite,
                ),
              ).animate().fadeIn(delay: 100.ms).slideX(
                  begin: -0.05, curve: Curves.easeOut),
              const SizedBox(height: AppSizes.md),

              // Gold progress bar
              Stack(
                children: [
                  Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.navy.withValues(alpha: 0.6),
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusFull),
                    ),
                  ),
                  AnimatedFractionallySizedBox(
                    duration: const Duration(milliseconds: 800),
                    curve: Curves.easeOutCubic,
                    widthFactor: progress,
                    child: Container(
                      height: 6,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.goldDim, AppColors.gold,
                              AppColors.goldLight],
                        ),
                        borderRadius:
                            BorderRadius.circular(AppSizes.radiusFull),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gold.withValues(alpha: 0.5),
                            blurRadius: 8,
                          )
                        ],
                      ),
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 200.ms),
              const SizedBox(height: AppSizes.xs),

              // Percentage label
              Text(
                total == 0
                    ? 'Add your first task below'
                    : '${(progress * 100).toStringAsFixed(0)}% complete',
                style: AppTextStyles.caption,
              ).animate().fadeIn(delay: 300.ms),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(
        begin: -0.1, curve: Curves.easeOut);
  }
}
