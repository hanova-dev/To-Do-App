// lib/features/task_form/add_edit_task_screen.dart
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/task_model.dart';
import '../../providers/task_provider.dart';

/// Shows the Add/Edit task bottom sheet.
void showTaskForm(BuildContext context, {TaskModel? task}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    transitionAnimationController: AnimationController(
      vsync: Navigator.of(context),
      duration: const Duration(milliseconds: 500),
    ),
    builder: (_) => AddEditTaskSheet(task: task),
  );
}

class AddEditTaskSheet extends ConsumerStatefulWidget {
  final TaskModel? task;
  const AddEditTaskSheet({super.key, this.task});

  @override
  ConsumerState<AddEditTaskSheet> createState() => _AddEditTaskSheetState();
}

class _AddEditTaskSheetState extends ConsumerState<AddEditTaskSheet>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descController;

  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  late Priority _selectedPriority;
  bool _isSaving = false;
  bool _timeWithoutDateError = false;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleController = TextEditingController(text: t?.title ?? '');
    _descController = TextEditingController(text: t?.description ?? '');
    _selectedDate = t?.dueDate;
    _selectedPriority = t?.priority ?? Priority.medium;

    if (t?.dueTimeMinutes != null) {
      _selectedTime = TimeOfDay(
        hour: t!.dueTimeMinutes! ~/ 60,
        minute: t.dueTimeMinutes! % 60,
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  // ── Pickers ───────────────────────────────────────────────────────────────

  Future<void> _pickDate() async {
    final initial = _selectedDate ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.gold,
            onPrimary: AppColors.navy,
            surface: AppColors.navyElevated,
            onSurface: AppColors.softWhite,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _timeWithoutDateError = false;
      });
    }
  }

  Future<void> _pickTime() async {
    final initial = _selectedTime ?? TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: initial,
      initialEntryMode: TimePickerEntryMode.input,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.gold,
            onPrimary: AppColors.navy,
            surface: AppColors.navyElevated,
            onSurface: AppColors.softWhite,
            secondary: AppColors.gold,
          ),
          timePickerTheme: TimePickerThemeData(
            backgroundColor: AppColors.navyElevated,
            hourMinuteColor: AppColors.navyLight,
            hourMinuteTextColor: AppColors.softWhite,
            dayPeriodColor: AppColors.navyLight,
            dayPeriodTextColor: AppColors.softWhite,
            dialBackgroundColor: AppColors.navyLight,
            dialHandColor: AppColors.gold,
            dialTextColor: AppColors.softWhite,
            entryModeIconColor: AppColors.gold,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
        // Validate: if time set but no date, show error
        _timeWithoutDateError = _selectedDate == null;
      });
    }
  }

  void _clearDate() {
    setState(() {
      _selectedDate = null;
      _selectedTime = null; // Clear time too since date is required for time
      _timeWithoutDateError = false;
    });
  }

  void _clearTime() {
    setState(() {
      _selectedTime = null;
      _timeWithoutDateError = false;
    });
  }

  // ── Save ─────────────────────────────────────────────────────────────────

  Future<void> _save() async {
    // Time-without-date validation
    if (_selectedTime != null && _selectedDate == null) {
      setState(() => _timeWithoutDateError = true);
      return;
    }

    if (!_formKey.currentState!.validate()) return;
    HapticFeedback.lightImpact();

    setState(() => _isSaving = true);

    final notifier = ref.read(taskProvider.notifier);
    final int? dueTimeMinutes = _selectedTime != null
        ? _selectedTime!.hour * 60 + _selectedTime!.minute
        : null;

    if (_isEditing) {
      // Check if deadline passed
      final updated = widget.task!.copyWith(
        title: _titleController.text.trim(),
        description: _descController.text.trim().isEmpty
            ? null
            : _descController.text.trim(),
        dueDate: _selectedDate,
        clearDueDate: _selectedDate == null,
        dueTimeMinutes: dueTimeMinutes,
        clearDueTime: dueTimeMinutes == null,
        priority: _selectedPriority,
      );
      await notifier.updateTask(updated);
    } else {
      await notifier.addTask(
        title: _titleController.text.trim(),
        description: _descController.text.trim().isEmpty
            ? null
            : _descController.text.trim(),
        dueDate: _selectedDate,
        dueTimeMinutes: dueTimeMinutes,
        priority: _selectedPriority,
      );
    }

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              _isEditing ? AppStrings.taskUpdated : AppStrings.taskAdded),
        ),
      );
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.navyLight.withValues(alpha: 0.95),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: const Border(
              top: BorderSide(color: AppColors.glassBorder, width: 1),
              left: BorderSide(color: AppColors.glassBorder, width: 1),
              right: BorderSide(color: AppColors.glassBorder, width: 1),
            ),
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: AppSizes.lg,
              right: AppSizes.lg,
              top: AppSizes.md,
              bottom: AppSizes.lg + bottomPadding,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Drag handle ──────────────────────────────────────
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.textHint,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ).animate().fadeIn(duration: 300.ms),
                  const SizedBox(height: AppSizes.md),

                  // ── Sheet title ──────────────────────────────────────
                  Text(
                    _isEditing ? AppStrings.editTask : AppStrings.addTask,
                    style: AppTextStyles.headingMedium,
                  ).animate().fadeIn(duration: 300.ms, delay: 50.ms)
                      .slideY(begin: -0.2, curve: Curves.easeOut),
                  const SizedBox(height: AppSizes.lg),

                  // ── Title field ──────────────────────────────────────
                  _GlassLabel(AppStrings.titleLabel)
                      .animate().fadeIn(delay: 80.ms),
                  const SizedBox(height: AppSizes.xs),
                  TextFormField(
                    controller: _titleController,
                    autofocus: !_isEditing,
                    textCapitalization: TextCapitalization.sentences,
                    style: AppTextStyles.bodyMedium,
                    decoration: InputDecoration(
                      hintText: AppStrings.titleHint,
                      hintStyle: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textHint),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty)
                            ? AppStrings.titleRequired
                            : null,
                  ).animate().fadeIn(delay: 100.ms).slideY(
                      begin: 0.1, curve: Curves.easeOut),
                  const SizedBox(height: AppSizes.md),

                  // ── Description field ────────────────────────────────
                  _GlassLabel(AppStrings.descriptionLabel)
                      .animate().fadeIn(delay: 130.ms),
                  const SizedBox(height: AppSizes.xs),
                  TextFormField(
                    controller: _descController,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    style: AppTextStyles.bodyMedium,
                    decoration: InputDecoration(
                      hintText: AppStrings.descriptionHint,
                      hintStyle: AppTextStyles.bodySmall
                          .copyWith(color: AppColors.textHint),
                    ),
                  ).animate().fadeIn(delay: 150.ms).slideY(
                      begin: 0.1, curve: Curves.easeOut),
                  const SizedBox(height: AppSizes.md),

                  // ── Date & Time row ──────────────────────────────────
                  _GlassLabel('Schedule (optional)')
                      .animate().fadeIn(delay: 180.ms),
                  const SizedBox(height: AppSizes.xs),
                  Row(
                    children: [
                      // Date picker button
                      Expanded(
                        child: _DateTimeTile(
                          icon: Icons.calendar_today_rounded,
                          label: _selectedDate != null
                              ? DateFormat('MMM d, yyyy').format(_selectedDate!)
                              : AppStrings.selectDate,
                          isSet: _selectedDate != null,
                          onTap: _pickDate,
                          onClear: _selectedDate != null ? _clearDate : null,
                        ),
                      ),
                      const SizedBox(width: AppSizes.sm),
                      // Time picker button
                      Expanded(
                        child: _DateTimeTile(
                          icon: Icons.schedule_rounded,
                          label: _selectedTime != null
                              ? _selectedTime!.format(context)
                              : AppStrings.selectTime,
                          isSet: _selectedTime != null,
                          hasError: _timeWithoutDateError,
                          onTap: _pickTime,
                          onClear: _selectedTime != null ? _clearTime : null,
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 200.ms).slideY(
                      begin: 0.1, curve: Curves.easeOut),

                  // Inline error: time without date
                  if (_timeWithoutDateError) ...[
                    const SizedBox(height: AppSizes.xs),
                    Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: AppColors.overdue, size: 14),
                        const SizedBox(width: 4),
                        Text(
                          AppStrings.dateRequiredForTime,
                          style: AppTextStyles.caption
                              .copyWith(color: AppColors.overdue),
                        ),
                      ],
                    ).animate().fadeIn().shake(hz: 4, offset: const Offset(4, 0)),
                  ],

                  // Selected date+time preview chip
                  if (_selectedDate != null) ...[
                    const SizedBox(height: AppSizes.sm),
                    _DateTimePreviewChip(
                        date: _selectedDate!, time: _selectedTime),
                  ],
                  const SizedBox(height: AppSizes.md),

                  // ── Priority selector ────────────────────────────────
                  _GlassLabel(AppStrings.priority)
                      .animate().fadeIn(delay: 230.ms),
                  const SizedBox(height: AppSizes.xs),
                  _PrioritySelector(
                    selected: _selectedPriority,
                    onChanged: (p) =>
                        setState(() => _selectedPriority = p),
                  ).animate().fadeIn(delay: 250.ms).slideY(
                      begin: 0.1, curve: Curves.easeOut),
                  const SizedBox(height: AppSizes.xl),

                  // ── Save button ──────────────────────────────────────
                  SizedBox(
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      child: _isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                color: AppColors.navy,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(_isEditing
                              ? AppStrings.update
                              : AppStrings.save),
                    ),
                  ).animate().fadeIn(delay: 280.ms).slideY(
                      begin: 0.2, curve: Curves.elasticOut),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Supporting widgets ────────────────────────────────────────────────────────

class _GlassLabel extends StatelessWidget {
  final String text;
  const _GlassLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.labelMedium.copyWith(color: AppColors.textSecondary),
    );
  }
}

class _DateTimeTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSet;
  final bool hasError;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _DateTimeTile({
    required this.icon,
    required this.label,
    required this.isSet,
    required this.onTap,
    this.hasError = false,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.navyElevated,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasError
                ? AppColors.overdue
                : isSet
                    ? AppColors.gold
                    : AppColors.glassBorder,
            width: isSet || hasError ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: hasError
                  ? AppColors.overdue
                  : isSet
                      ? AppColors.gold
                      : AppColors.textHint,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: hasError
                      ? AppColors.overdue
                      : isSet
                          ? AppColors.softWhite
                          : AppColors.textHint,
                  fontSize: 12,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: const Icon(Icons.close, size: 14,
                    color: AppColors.textSecondary),
              ),
          ],
        ),
      ),
    );
  }
}

class _DateTimePreviewChip extends StatelessWidget {
  final DateTime date;
  final TimeOfDay? time;

  const _DateTimePreviewChip({required this.date, this.time});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM d').format(date);
    final timeStr = time?.format(context);
    final label = timeStr != null ? '$dateStr · $timeStr' : dateStr;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.event_rounded,
                  size: 13, color: AppColors.gold),
              const SizedBox(width: 5),
              Text(label, style: AppTextStyles.goldLabel),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 200.ms).scale(begin: const Offset(0.9, 0.9));
  }
}

class _PrioritySelector extends StatelessWidget {
  final Priority selected;
  final ValueChanged<Priority> onChanged;

  const _PrioritySelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: Priority.values.map((p) {
        final isSelected = p == selected;
        final color = _color(p);
        final label = _label(p);
        return Expanded(
          child: GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              onChanged(p);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: EdgeInsets.only(
                right: p != Priority.high ? AppSizes.sm : 0,
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? color.withValues(alpha: 0.18)
                    : AppColors.navyElevated,
                borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                border: Border.all(
                  color: isSelected ? color : AppColors.glassBorder,
                  width: isSelected ? 1.5 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: color.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        )
                      ]
                    : [],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 3D ribbon-like priority dot
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? color
                          : color.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: color.withValues(alpha: 0.5),
                                blurRadius: 8,
                                spreadRadius: 1,
                              )
                            ]
                          : [],
                    ),
                    child: isSelected
                        ? const Icon(Icons.check,
                            size: 14, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? color : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Color _color(Priority p) {
    switch (p) {
      case Priority.low:
        return AppColors.priorityLow;
      case Priority.medium:
        return AppColors.priorityMedium;
      case Priority.high:
        return AppColors.priorityHigh;
    }
  }

  String _label(Priority p) {
    switch (p) {
      case Priority.low:
        return AppStrings.low;
      case Priority.medium:
        return AppStrings.medium;
      case Priority.high:
        return AppStrings.high;
    }
  }
}
