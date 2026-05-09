// lib/features/home/widgets/expired_archive_sheet.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/task_model.dart';
import '../../../providers/task_provider.dart';

void showExpiredArchive(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    builder: (_) => const ExpiredArchiveSheet(),
  );
}

class ExpiredArchiveSheet extends ConsumerWidget {
  const ExpiredArchiveSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(taskProvider.notifier);
    final archived = notifier.archivedTasks;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.75,
          decoration: BoxDecoration(
            color: AppColors.navyLight.withValues(alpha: 0.95),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: const Border(
              top: BorderSide(color: AppColors.glassBorder),
              left: BorderSide(color: AppColors.glassBorder),
              right: BorderSide(color: AppColors.glassBorder),
            ),
          ),
          child: Column(
            children: [
              // ── Handle + header ───────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.md,
                    AppSizes.lg, AppSizes.sm),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.textHint,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: AppSizes.md),
                    Row(
                      children: [
                        const Icon(Icons.archive_outlined,
                            color: AppColors.gold, size: 22),
                        const SizedBox(width: AppSizes.sm),
                        Text(
                          AppStrings.expiredArchive,
                          style: AppTextStyles.headingSmall,
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: AppColors.gold.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            '${archived.length}',
                            style: AppTextStyles.goldLabel,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSizes.sm),
                    Divider(color: AppColors.divider),
                  ],
                ),
              ),

              // ── List ──────────────────────────────────────────────────
              Expanded(
                child: archived.isEmpty
                    ? _buildEmpty()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSizes.lg, vertical: AppSizes.sm),
                        itemCount: archived.length,
                        itemBuilder: (ctx, i) => _ArchiveTile(
                          task: archived[i],
                          onRestore: () async {
                            HapticFeedback.lightImpact();
                            await notifier.restoreFromArchive(archived[i].id);
                            if (ctx.mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(
                                    content: Text(AppStrings.taskRestored)),
                              );
                            }
                          },
                          onDelete: () async {
                            HapticFeedback.lightImpact();
                            await notifier.permanentlyDelete(archived[i].id);
                          },
                        ).animate().fadeIn(delay: (i * 50).ms).slideX(
                              begin: 0.05,
                              duration: 300.ms,
                              curve: Curves.easeOut,
                            ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.inbox_outlined,
              size: 56, color: AppColors.textHint),
          const SizedBox(height: AppSizes.md),
          Text(AppStrings.archiveEmpty, style: AppTextStyles.headingSmall),
          const SizedBox(height: AppSizes.xs),
          Text(AppStrings.archiveEmptyHint,
              style: AppTextStyles.bodySmall, textAlign: TextAlign.center),
        ],
      )
          .animate()
          .fadeIn(duration: 400.ms)
          .slideY(begin: 0.2, curve: Curves.easeOut),
    );
  }
}

class _ArchiveTile extends StatelessWidget {
  final TaskModel task;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  const _ArchiveTile({
    required this.task,
    required this.onRestore,
    required this.onDelete,
  });

  String _priorityLabel(Priority p) {
    switch (p) {
      case Priority.low:
        return 'Low';
      case Priority.medium:
        return 'Med';
      case Priority.high:
        return 'High';
    }
  }

  Color _priorityColor(Priority p) {
    switch (p) {
      case Priority.low:
        return AppColors.priorityLow;
      case Priority.medium:
        return AppColors.priorityMedium;
      case Priority.high:
        return AppColors.priorityHigh;
    }
  }

  @override
  Widget build(BuildContext context) {
    final archivedAt = task.archivedAt;
    final archivedStr = archivedAt != null
        ? DateFormat('MMM d, h:mm a').format(archivedAt)
        : '';
    final reasonLabel = task.archivedReason == 'expired'
        ? AppStrings.expiredLabel
        : AppStrings.archivedManualLabel;
    final reasonColor = task.archivedReason == 'expired'
        ? AppColors.overdue
        : AppColors.textSecondary;
    final priorityColor = _priorityColor(task.priority);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.navyElevated.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.glassBorder.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Title + reason badge
          Row(
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.textSecondary,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: AppColors.textHint,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: reasonColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: reasonColor.withValues(alpha: 0.3)),
                ),
                child: Text(reasonLabel,
                    style: AppTextStyles.caption.copyWith(color: reasonColor)),
              ),
            ],
          ),

          // Priority + archived date
          const SizedBox(height: 6),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: priorityColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _priorityLabel(task.priority),
                  style: AppTextStyles.caption
                      .copyWith(color: priorityColor, fontSize: 10),
                ),
              ),
              if (archivedStr.isNotEmpty) ...[
                const SizedBox(width: AppSizes.sm),
                Icon(Icons.access_time_rounded,
                    size: 10, color: AppColors.textHint),
                const SizedBox(width: 3),
                Text(archivedStr,
                    style: AppTextStyles.caption.copyWith(fontSize: 10)),
              ],
            ],
          ),

          // Actions
          const SizedBox(height: AppSizes.sm),
          Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  onPressed: onRestore,
                  icon: const Icon(Icons.restore_rounded, size: 16),
                  label: Text(AppStrings.restore,
                      style: AppTextStyles.caption.copyWith(
                          color: AppColors.gold, fontWeight: FontWeight.w600)),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.gold,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    backgroundColor: AppColors.gold.withValues(alpha: 0.08),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.sm),
              Expanded(
                child: TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded, size: 16),
                  label: Text(AppStrings.deletePermanently,
                      style: AppTextStyles.caption.copyWith(
                          color: AppColors.overdue, fontWeight: FontWeight.w600)),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.overdue,
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    backgroundColor: AppColors.overdue.withValues(alpha: 0.08),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
