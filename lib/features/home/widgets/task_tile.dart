// lib/features/home/widgets/task_tile.dart
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../data/models/task_model.dart';

/// A premium frosted-glass task card with 3D animations.
class TaskTile extends StatefulWidget {
  final TaskModel task;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final int index;

  const TaskTile({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onTap,
    this.index = 0,
  });

  @override
  State<TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends State<TaskTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeIn),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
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

  String? _countdownLabel() {
    final dl = widget.task.deadline;
    if (dl == null || widget.task.isCompleted) return null;
    final now = DateTime.now();
    final diff = dl.difference(now);
    if (diff.isNegative) return null;
    if (diff.inDays > 0) return null; // Only show within 24h
    if (diff.inHours > 0) return '${diff.inHours}h left';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m left';
    return 'Due now';
  }

  String _formatDeadline() {
    final d = widget.task.dueDate;
    if (d == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final taskDay = DateTime(d.year, d.month, d.day);

    String datePart;
    if (taskDay == today) {
      datePart = 'Today';
    } else if (taskDay == today.add(const Duration(days: 1))) {
      datePart = 'Tomorrow';
    } else {
      datePart =
          '${_monthAbbr(d.month)} ${d.day}';
    }

    if (widget.task.hasDueTime && widget.task.dueTimeMinutes != null) {
      final h = widget.task.dueTimeMinutes! ~/ 60;
      final m = widget.task.dueTimeMinutes! % 60;
      final suffix = h >= 12 ? 'PM' : 'AM';
      final displayHour = h > 12 ? h - 12 : (h == 0 ? 12 : h);
      final timePart =
          '$displayHour:${m.toString().padLeft(2, '0')} $suffix';
      return '$datePart · $timePart';
    }
    return datePart;
  }

  String _monthAbbr(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

  bool get _isOverdue {
    final dl = widget.task.deadline;
    if (dl == null || widget.task.isCompleted) return false;
    if (!widget.task.hasDueTime) {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final taskDay = DateTime(widget.task.dueDate!.year,
          widget.task.dueDate!.month, widget.task.dueDate!.day);
      return taskDay.isBefore(today);
    }
    return dl.isBefore(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final priorityColor = _priorityColor(widget.task.priority);
    final countdown = _countdownLabel();
    final deadlineStr = _formatDeadline();
    final isCompleted = widget.task.isCompleted;

    return Animate(
      effects: [
        // 3D flip-in entry animation staggered by index
        FadeEffect(
          duration: 400.ms,
          delay: (widget.index * 60).ms,
          curve: Curves.easeOut,
        ),
        SlideEffect(
          begin: const Offset(0.05, 0),
          duration: 400.ms,
          delay: (widget.index * 60).ms,
          curve: Curves.easeOut,
        ),
      ],
      child: GestureDetector(
        onTapDown: (_) => _pressController.forward(),
        onTapUp: (_) {
          _pressController.reverse();
          widget.onTap();
        },
        onTapCancel: () => _pressController.reverse(),
        child: AnimatedBuilder(
          animation: _scaleAnim,
          builder: (context, child) => Transform.scale(
            scale: _scaleAnim.value,
            alignment: Alignment.center,
            child: child,
          ),
          child: _buildCard(priorityColor, countdown, deadlineStr, isCompleted),
        ),
      ),
    );
  }

  Widget _buildCard(
    Color priorityColor,
    String? countdown,
    String deadlineStr,
    bool isCompleted,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.sm),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              color: isCompleted
                  ? AppColors.navyLight.withValues(alpha: 0.6)
                  : AppColors.navyLight.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isCompleted
                    ? AppColors.glassBorder.withValues(alpha: 0.3)
                    : AppColors.glassBorder,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.cardShadow.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
                if (!isCompleted)
                  BoxShadow(
                    color: priorityColor.withValues(alpha: 0.06),
                    blurRadius: 16,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: Stack(
              children: [
                // Grain texture overlay
                Positioned.fill(
                  child: CustomPaint(painter: _GrainPainter()),
                ),

                // Priority glow accent at top
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          priorityColor.withValues(alpha: 0.0),
                          priorityColor.withValues(alpha: isCompleted ? 0.2 : 0.6),
                          priorityColor.withValues(alpha: 0.0),
                        ],
                      ),
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16)),
                    ),
                  ),
                ),

                // Main content
                Padding(
                  padding: const EdgeInsets.all(AppSizes.md),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Checkbox
                      GestureDetector(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          widget.onToggle();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: isCompleted
                                ? AppColors.gold
                                : Colors.transparent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isCompleted
                                  ? AppColors.gold
                                  : AppColors.textSecondary,
                              width: 2,
                            ),
                            boxShadow: isCompleted
                                ? [
                                    BoxShadow(
                                      color: AppColors.gold.withValues(alpha: 0.4),
                                      blurRadius: 8,
                                      spreadRadius: 1,
                                    )
                                  ]
                                : [],
                          ),
                          child: isCompleted
                              ? const Icon(Icons.check_rounded,
                                  size: 14, color: AppColors.navy)
                              : null,
                        ),
                      ),
                      const SizedBox(width: AppSizes.md),

                      // Text content
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Title
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: isCompleted
                                    ? AppColors.textHint
                                    : AppColors.softWhite,
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                decorationColor: AppColors.textHint,
                                fontWeight: FontWeight.w600,
                              ),
                              child: Text(
                                widget.task.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),

                            // Description
                            if (widget.task.description != null &&
                                widget.task.description!.isNotEmpty) ...[
                              const SizedBox(height: 3),
                              Text(
                                widget.task.description!,
                                style: AppTextStyles.caption,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],

                            const SizedBox(height: 8),

                            // Chips row
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                // Priority ribbon chip
                                _PriorityChip(
                                    label: _priorityLabel(widget.task.priority),
                                    color: priorityColor),

                                // Deadline chip
                                if (deadlineStr.isNotEmpty)
                                  _DeadlineChip(
                                    label: deadlineStr,
                                    isOverdue: _isOverdue,
                                    isCompleted: isCompleted,
                                  ),

                                // Countdown badge
                                if (countdown != null)
                                  _CountdownBadge(label: countdown),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Sub-widgets ────────────────────────────────────────────────────────────────

class _PriorityChip extends StatelessWidget {
  final String label;
  final Color color;
  const _PriorityChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 4),
          Text(label,
              style: AppTextStyles.caption.copyWith(
                  color: color, fontWeight: FontWeight.w700, fontSize: 10)),
        ],
      ),
    );
  }
}

class _DeadlineChip extends StatelessWidget {
  final String label;
  final bool isOverdue;
  final bool isCompleted;
  const _DeadlineChip(
      {required this.label, required this.isOverdue, required this.isCompleted});

  @override
  Widget build(BuildContext context) {
    final color = isCompleted
        ? AppColors.textHint
        : isOverdue
            ? AppColors.overdue
            : AppColors.gold;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOverdue ? Icons.warning_amber_rounded : Icons.event_rounded,
            size: 10,
            color: color,
          ),
          const SizedBox(width: 3),
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
                color: color,
                fontWeight: isOverdue ? FontWeight.w700 : FontWeight.w500,
                fontSize: 10),
          ),
        ],
      ),
    );
  }
}

class _CountdownBadge extends StatelessWidget {
  final String label;
  const _CountdownBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.countdown.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: AppColors.countdown.withValues(alpha: 0.5), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: AppColors.countdown.withValues(alpha: 0.2),
            blurRadius: 6,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, size: 10, color: AppColors.countdown),
          const SizedBox(width: 3),
          Text(
            label,
            style: AppTextStyles.countdownBadge,
          ),
        ],
      ),
    )
        .animate(onPlay: (c) => c.repeat(reverse: true))
        .fadeIn(duration: 600.ms, curve: Curves.easeInOut)
        .then()
        .custom(
          duration: 1200.ms,
          builder: (ctx, v, child) => Opacity(
            opacity: 0.6 + 0.4 * math.sin(v * math.pi),
            child: child,
          ),
        );
  }
}

/// Lightweight grain texture painter.
class _GrainPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.015)
      ..strokeWidth = 0.5;
    final rand = math.Random(42);
    for (int i = 0; i < 120; i++) {
      final x = rand.nextDouble() * size.width;
      final y = rand.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), 0.5, paint);
    }
  }

  @override
  bool shouldRepaint(_GrainPainter old) => false;
}
