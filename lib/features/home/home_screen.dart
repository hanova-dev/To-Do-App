// lib/features/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../data/models/task_model.dart';
import '../../providers/task_provider.dart';
import '../../shared/widgets/empty_state.dart';
import '../task_form/add_edit_task_screen.dart';
import 'widgets/summary_card.dart';
import 'widgets/task_tile.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(taskProvider);
    final notifier = ref.read(taskProvider.notifier);

    final todayTasks = notifier.todayTasks;
    final overdueTasks = notifier.overdueTasks;
    final upcomingTasks = notifier.upcomingTasks;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSizes.md),
            child: CircleAvatar(
              backgroundColor: AppColors.primaryLight,
              radius: 18,
              child: const Icon(
                Icons.person_outline_rounded,
                color: AppColors.primary,
                size: AppSizes.iconMd,
              ),
            ),
          ),
        ],
      ),
      body: tasks.isEmpty
          ? const EmptyState()
          : ListView(
              padding: const EdgeInsets.all(AppSizes.md),
              children: [
                // ── Summary card ──────────────────────────────────────
                SummaryCard(todayTasks: todayTasks),
                const SizedBox(height: AppSizes.lg),

                // ── Overdue section ───────────────────────────────────
                if (overdueTasks.isNotEmpty) ...[
                  _SectionHeader(
                    title: AppStrings.overdueTasks,
                    count: overdueTasks.length,
                    color: AppColors.overdue,
                  ),
                  const SizedBox(height: AppSizes.sm),
                  ...overdueTasks.map((t) => _buildSlidableTask(
                      context, ref, t, notifier)),
                  const SizedBox(height: AppSizes.lg),
                ],

                // ── Today section ──────────────────────────────────────
                _SectionHeader(
                  title: AppStrings.todayTasks,
                  count: todayTasks.length,
                  color: AppColors.primary,
                ),
                const SizedBox(height: AppSizes.sm),
                if (todayTasks.isEmpty)
                  const EmptyState(
                    message: 'No tasks for today',
                    hint: 'Enjoy your free time or add a task!',
                  )
                else
                  ...todayTasks.map((t) => _buildSlidableTask(
                      context, ref, t, notifier)),

                // ── Upcoming section ───────────────────────────────────
                if (upcomingTasks.isNotEmpty) ...[
                  const SizedBox(height: AppSizes.lg),
                  _SectionHeader(
                    title: AppStrings.upcomingTasks,
                    count: upcomingTasks.length,
                    color: AppColors.success,
                  ),
                  const SizedBox(height: AppSizes.sm),
                  ...upcomingTasks.map((t) => _buildSlidableTask(
                      context, ref, t, notifier)),
                ],

                const SizedBox(height: 80), // FAB clearance
              ],
            ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add_task_fab',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  /// Builds a task tile wrapped in a Slidable for swipe-to-delete.
  Widget _buildSlidableTask(
    BuildContext context,
    WidgetRef ref,
    TaskModel task,
    TaskNotifier notifier,
  ) {
    return Slidable(
      key: ValueKey(task.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (_) => _deleteTask(context, notifier, task),
            backgroundColor: AppColors.priorityHigh,
            foregroundColor: Colors.white,
            icon: Icons.delete_outline_rounded,
            label: 'Delete',
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(AppSizes.radiusMd),
            ),
          ),
        ],
      ),
      child: TaskTile(
        task: task,
        onToggle: () => notifier.toggleComplete(task.id),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => AddEditTaskScreen(task: task)),
        ),
      ),
    );
  }

  /// Deletes the task and shows an undo SnackBar.
  void _deleteTask(
    BuildContext context,
    TaskNotifier notifier,
    TaskModel task,
  ) {
    notifier.deleteTask(task.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${task.title} deleted'),
        action: SnackBarAction(
          label: AppStrings.undo,
          textColor: AppColors.primaryLight,
          onPressed: () => notifier.restoreTask(task),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }
}

/// A section header with a label and task count badge.
class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final Color color;

  const _SectionHeader({
    required this.title,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 18,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}
