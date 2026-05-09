// lib/features/home/home_screen.dart
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/task_model.dart';
import '../../providers/task_provider.dart';
import '../../shared/widgets/empty_state.dart';
import '../task_form/add_edit_task_screen.dart';
import '../settings/settings_screen.dart';
import 'widgets/expired_archive_sheet.dart';
import 'widgets/summary_card.dart';
import 'widgets/task_tile.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with TickerProviderStateMixin {
  // ── Launch animation ──────────────────────────────────────────────────────
  late AnimationController _launchController;
  late Animation<double> _titleTiltAnim;
  late Animation<double> _titleOpacityAnim;

  // ── FAB pulse animation ───────────────────────────────────────────────────
  late AnimationController _fabPulseController;
  late Animation<double> _fabGlowAnim;

  @override
  void initState() {
    super.initState();

    // Launch: title drops with 3D tilt → settles flat
    _launchController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _titleTiltAnim = Tween<double>(begin: -0.15, end: 0.0).animate(
      CurvedAnimation(
          parent: _launchController,
          curve: const Interval(0.0, 0.7, curve: Curves.elasticOut)),
    );
    _titleOpacityAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _launchController,
          curve: const Interval(0.0, 0.4, curve: Curves.easeOut)),
    );
    _launchController.forward();

    // FAB: continuous slow glow pulse
    _fabPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _fabGlowAnim = Tween<double>(begin: 4, end: 18).animate(
      CurvedAnimation(parent: _fabPulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _launchController.dispose();
    _fabPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(taskProvider);
    final notifier = ref.read(taskProvider.notifier);

    final allTodayTasks = notifier.allTodayTasks;
    final todayTasks = notifier.todayTasks;
    final overdueTasks = notifier.overdueTasks;
    final upcomingTasks = notifier.upcomingTasks;
    final undatedTasks = notifier.undatedTasks;

    final allEmpty = tasks.isEmpty;

    return Scaffold(
      backgroundColor: AppColors.navy,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(context),
      body: Stack(
        children: [
          // ── Background grain texture ────────────────────────────────
          Positioned.fill(
            child: CustomPaint(painter: _BackgroundPainter()),
          ),

          // ── Background radial glow ──────────────────────────────────
          Positioned(
            top: -100,
            right: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.gold.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ── Content ────────────────────────────────────────────────
          allEmpty
              ? const Padding(
                  padding: EdgeInsets.only(top: 100),
                  child: EmptyState(),
                )
              : _buildTaskList(
                  context, notifier, allTodayTasks, todayTasks, overdueTasks,
                  upcomingTasks, undatedTasks),
        ],
      ),
      floatingActionButton: _buildFAB(context),
    );
  }

  // ── AppBar ─────────────────────────────────────────────────────────────────

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: AnimatedBuilder(
        animation: _launchController,
        builder: (context, child) => Opacity(
          opacity: _titleOpacityAnim.value,
          child: Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.002)
              ..rotateX(_titleTiltAnim.value),
            alignment: Alignment.center,
            child: child,
          ),
        ),
        child: Text(
          AppStrings.appName,
          style: GoogleFonts.playfairDisplay(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: AppColors.softWhite,
          ),
        ),
      ),
      actions: [
        // Archive menu
        IconButton(
          icon: const Icon(Icons.archive_outlined, color: AppColors.textSecondary),
          tooltip: AppStrings.expiredArchive,
          onPressed: () => showExpiredArchive(context),
        ),
        // Settings
        IconButton(
          icon: const Icon(Icons.settings_outlined,
              color: AppColors.textSecondary),
          tooltip: AppStrings.settings,
          onPressed: () => Navigator.push(
            context,
            PageRouteBuilder(
              pageBuilder: (context2, animation, secondaryAnim) => const SettingsScreen(),
              transitionsBuilder: (ctx2, anim, secAnim, child) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.05, 0),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  // ── Task list ─────────────────────────────────────────────────────────────

  Widget _buildTaskList(
    BuildContext context,
    TaskNotifier notifier,
    List<TaskModel> allTodayTasks,
    List<TaskModel> todayTasks,
    List<TaskModel> overdueTasks,
    List<TaskModel> upcomingTasks,
    List<TaskModel> undatedTasks,
  ) {
    int cardIndex = 0;

    return ListView(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + kToolbarHeight + AppSizes.sm,
        left: AppSizes.md,
        right: AppSizes.md,
        bottom: 100,
      ),
      children: [
        // Summary card
        SummaryCard(todayTasks: allTodayTasks),
        const SizedBox(height: AppSizes.lg),

        // ── Overdue ─────────────────────────────────────────────────────
        if (overdueTasks.isNotEmpty) ...[
          _SectionHeader(
            title: AppStrings.overdueTasks,
            count: overdueTasks.length,
            color: AppColors.overdue,
          ),
          const SizedBox(height: AppSizes.sm),
          ...overdueTasks.map((t) {
            final idx = cardIndex++;
            return _buildSlidableTask(context, t, notifier, idx);
          }),
          const SizedBox(height: AppSizes.lg),
        ],

        // ── Today ────────────────────────────────────────────────────────
        _SectionHeader(
          title: AppStrings.todayTasks,
          count: todayTasks.length,
          color: AppColors.gold,
        ),
        const SizedBox(height: AppSizes.sm),
        if (todayTasks.isEmpty)
          const EmptyState(
            message: 'No tasks for today',
            hint: 'Enjoy your day or add a task!',
          )
        else
          ...todayTasks.map((t) {
            final idx = cardIndex++;
            return _buildSlidableTask(context, t, notifier, idx);
          }),

        // ── Upcoming ─────────────────────────────────────────────────────
        if (upcomingTasks.isNotEmpty) ...[
          const SizedBox(height: AppSizes.lg),
          _SectionHeader(
            title: AppStrings.upcomingTasks,
            count: upcomingTasks.length,
            color: AppColors.success,
          ),
          const SizedBox(height: AppSizes.sm),
          ...upcomingTasks.map((t) {
            final idx = cardIndex++;
            return _buildSlidableTask(context, t, notifier, idx);
          }),
        ],

        // ── No due date ───────────────────────────────────────────────────
        if (undatedTasks.isNotEmpty) ...[
          const SizedBox(height: AppSizes.lg),
          _SectionHeader(
            title: AppStrings.noDateTasks,
            count: undatedTasks.length,
            color: AppColors.textSecondary,
          ),
          const SizedBox(height: AppSizes.sm),
          ...undatedTasks.map((t) {
            final idx = cardIndex++;
            return _buildSlidableTask(context, t, notifier, idx);
          }),
        ],
      ],
    );
  }

  // ── Slidable task ─────────────────────────────────────────────────────────

  Widget _buildSlidableTask(
    BuildContext context,
    TaskModel task,
    TaskNotifier notifier,
    int index,
  ) {
    return Slidable(
      key: ValueKey(task.id),
      // Swipe right → complete (green)
      startActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (_) {
              HapticFeedback.mediumImpact();
              notifier.toggleComplete(task.id);
            },
            backgroundColor: AppColors.priorityLow,
            foregroundColor: Colors.white,
            icon: Icons.check_rounded,
            label: task.isCompleted ? 'Undo' : 'Done',
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(AppSizes.radiusMd),
            ),
          ),
        ],
      ),
      // Swipe left → delete (red)
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.35,
        dismissible: DismissiblePane(onDismissed: () async {
          HapticFeedback.heavyImpact();
          await notifier.deleteTask(task.id);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${task.title} deleted'),
                action: SnackBarAction(
                  label: AppStrings.undo,
                  onPressed: () => notifier.restoreTask(task),
                ),
                duration: const Duration(seconds: 3),
              ),
            );
          }
        }),
        children: [
          SlidableAction(
            onPressed: (_) async {
              HapticFeedback.heavyImpact();
              await notifier.deleteTask(task.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${task.title} deleted'),
                    action: SnackBarAction(
                      label: AppStrings.undo,
                      onPressed: () => notifier.restoreTask(task),
                    ),
                  ),
                );
              }
            },
            backgroundColor: AppColors.overdue,
            foregroundColor: Colors.white,
            icon: Icons.delete_outline_rounded,
            label: 'Delete',
          ),
          SlidableAction(
            onPressed: (_) async {
              HapticFeedback.lightImpact();
              await notifier.archiveTask(task.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text(AppStrings.taskArchived)),
                );
              }
            },
            backgroundColor: AppColors.navyElevated,
            foregroundColor: AppColors.gold,
            icon: Icons.archive_outlined,
            label: 'Archive',
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(AppSizes.radiusMd),
            ),
          ),
        ],
      ),
      child: TaskTile(
        task: task,
        index: index,
        onToggle: () {
          HapticFeedback.mediumImpact();
          notifier.toggleComplete(task.id);
        },
        onTap: () {
          // Check if deadline passed in edit mode
          if (task.isExpired) {
            _showDeadlinePassedDialog(context, task, notifier);
          } else {
            showTaskForm(context, task: task);
          }
        },
      ),
    );
  }

  // ── FAB ───────────────────────────────────────────────────────────────────

  Widget _buildFAB(BuildContext context) {
    return AnimatedBuilder(
      animation: _fabGlowAnim,
      builder: (context, child) => Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.gold.withValues(alpha: 0.35),
              blurRadius: _fabGlowAnim.value,
              spreadRadius: 2,
            ),
          ],
        ),
        child: child,
      ),
      child: FloatingActionButton(
        heroTag: 'add_task_fab',
        onPressed: () {
          HapticFeedback.lightImpact();
          showTaskForm(context);
        },
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.navy,
        elevation: 0,
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  // ── Dialogs ───────────────────────────────────────────────────────────────

  void _showDeadlinePassedDialog(
    BuildContext context,
    TaskModel task,
    TaskNotifier notifier,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(AppStrings.deadlinePassed),
        content: Text(AppStrings.deadlinePassedBody),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              notifier.archiveTask(task.id);
            },
            child: Text(AppStrings.archiveNow,
                style: TextStyle(color: AppColors.overdue)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              showTaskForm(context, task: task);
            },
            child: const Text(AppStrings.updateDeadline),
          ),
        ],
      ),
    );
  }
}

// ── Section Header ────────────────────────────────────────────────────────────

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
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [color, color.withValues(alpha: 0.3)],
            ),
            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
          ),
        ),
        const SizedBox(width: AppSizes.sm),
        Text(title, style: AppTextStyles.sectionTitle),
        const SizedBox(width: AppSizes.sm),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppSizes.radiusFull),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Text(
            '$count',
            style: AppTextStyles.caption.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.05);
  }
}

// ── Background Grain Painter ──────────────────────────────────────────────────

class _BackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rand = math.Random(17);
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.012)
      ..strokeWidth = 0.5;
    for (int i = 0; i < 300; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), rand.nextDouble() * 0.8, paint);
    }
  }

  @override
  bool shouldRepaint(_BackgroundPainter old) => false;
}
