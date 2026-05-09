// lib/features/settings/settings_screen.dart
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../data/models/notification_settings_model.dart';
import '../../providers/settings_provider.dart';
import '../../services/notification_service.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.navy,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: Text(AppStrings.settings, style: AppTextStyles.headingMedium),
        leading: const BackButton(color: AppColors.softWhite),
      ),
      body: Stack(
        children: [
          // Grain background
          Positioned.fill(
            child: CustomPaint(painter: _GrainBgPainter()),
          ),
          ListView(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + kToolbarHeight + AppSizes.md,
              left: AppSizes.md,
              right: AppSizes.md,
              bottom: AppSizes.xl,
            ),
            children: [
              // ── Notifications section ──────────────────────────────────────
              _SectionLabel(AppStrings.notifications),
              const SizedBox(height: AppSizes.sm),

              _GlassCard(
                children: [
                  _SettingsTile(
                    icon: Icons.notifications_outlined,
                    title: AppStrings.enableNotifications,
                    trailing: Switch(
                      value: settings.enabled,
                      onChanged: (v) async {
                        HapticFeedback.selectionClick();
                        await notifier.setEnabled(v);
                        if (v) {
                          await NotificationService().requestPermissions();
                        }
                      },
                    ),
                  ),
                ],
              ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

              const SizedBox(height: AppSizes.md),

              // ── Quiet hours section ───────────────────────────────────────
              _SectionLabel(AppStrings.quietHours),
              const SizedBox(height: AppSizes.sm),

              _GlassCard(
                children: [
                  _SettingsTile(
                    icon: Icons.bedtime_outlined,
                    title: AppStrings.quietHoursStart,
                    subtitle: _formatHour(settings.quietStartHour, settings.quietStartMinute),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                          hour: settings.quietStartHour,
                          minute: settings.quietStartMinute,
                        ),
                        builder: _darkTimePicker,
                      );
                      if (picked != null) {
                        await notifier.setQuietStart(picked.hour, picked.minute);
                      }
                    },
                  ),
                  Divider(color: AppColors.divider, height: 1),
                  _SettingsTile(
                    icon: Icons.wb_sunny_outlined,
                    title: AppStrings.quietHoursEnd,
                    subtitle: _formatHour(settings.quietEndHour, settings.quietEndMinute),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(
                          hour: settings.quietEndHour,
                          minute: settings.quietEndMinute,
                        ),
                        builder: _darkTimePicker,
                      );
                      if (picked != null) {
                        await notifier.setQuietEnd(picked.hour, picked.minute);
                      }
                    },
                  ),
                ],
              ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1),

              const SizedBox(height: AppSizes.md),

              // ── Notification style section ────────────────────────────────
              _SectionLabel(AppStrings.notificationStyle),
              const SizedBox(height: AppSizes.sm),

              _GlassCard(
                children: [
                  _StyleOption(
                    title: AppStrings.full,
                    subtitle: AppStrings.fullHint,
                    icon: Icons.notifications_active_outlined,
                    selected: settings.style == NotificationStyle.full,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      notifier.setStyle(NotificationStyle.full);
                    },
                  ),
                  Divider(color: AppColors.divider, height: 1),
                  _StyleOption(
                    title: AppStrings.minimal,
                    subtitle: AppStrings.minimalHint,
                    icon: Icons.notifications_none_outlined,
                    selected: settings.style == NotificationStyle.minimal,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      notifier.setStyle(NotificationStyle.minimal);
                    },
                  ),
                ],
              ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),

              const SizedBox(height: AppSizes.xl),

              // ── App info ──────────────────────────────────────────────────
              Center(
                child: Column(
                  children: [
                    Text('Daily Tasks', style: AppTextStyles.sectionTitle),
                    const SizedBox(height: 4),
                    Text('v2.0.0 — Smart Scheduler Edition',
                        style: AppTextStyles.caption),
                  ],
                ),
              ).animate().fadeIn(delay: 300.ms),
            ],
          ),
        ],
      ),
    );
  }

  static Widget _darkTimePicker(BuildContext ctx, Widget? child) {
    return Theme(
      data: Theme.of(ctx).copyWith(
        colorScheme: const ColorScheme.dark(
          primary: AppColors.gold,
          onPrimary: AppColors.navy,
          surface: AppColors.navyElevated,
          onSurface: AppColors.softWhite,
        ),
        timePickerTheme: TimePickerThemeData(
          backgroundColor: AppColors.navyElevated,
          hourMinuteColor: AppColors.navyLight,
          hourMinuteTextColor: AppColors.softWhite,
          dialBackgroundColor: AppColors.navyLight,
          dialHandColor: AppColors.gold,
          dialTextColor: AppColors.softWhite,
          entryModeIconColor: AppColors.gold,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      child: child!,
    );
  }

  static String _formatHour(int hour, int minute) {
    final suffix = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:${minute.toString().padLeft(2, '0')} $suffix';
  }
}

// ── Supporting widgets ─────────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 4),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.caption.copyWith(
          letterSpacing: 1.2,
          color: AppColors.gold.withValues(alpha: 0.7),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final List<Widget> children;
  const _GlassCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.navyLight.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Column(children: children),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.gold.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.gold, size: 18),
      ),
      title: Text(title, style: AppTextStyles.labelMedium),
      subtitle: subtitle != null
          ? Text(subtitle!, style: AppTextStyles.caption)
          : null,
      trailing: trailing ??
          (onTap != null
              ? const Icon(Icons.chevron_right_rounded,
                  color: AppColors.textSecondary, size: 20)
              : null),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: 4),
    );
  }
}

class _StyleOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _StyleOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: selected
              ? AppColors.gold.withValues(alpha: 0.2)
              : AppColors.navyElevated,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected
                ? AppColors.gold.withValues(alpha: 0.5)
                : Colors.transparent,
          ),
        ),
        child: Icon(
          icon,
          color: selected ? AppColors.gold : AppColors.textSecondary,
          size: 18,
        ),
      ),
      title: Text(
        title,
        style: AppTextStyles.labelMedium.copyWith(
          color: selected ? AppColors.gold : AppColors.softWhite,
        ),
      ),
      subtitle: Text(subtitle, style: AppTextStyles.caption),
      trailing: selected
          ? const Icon(Icons.check_circle_rounded,
              color: AppColors.gold, size: 20)
          : null,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: 4),
    );
  }
}

class _GrainBgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rand = math.Random(23);
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.01);
    for (int i = 0; i < 200; i++) {
      canvas.drawCircle(
        Offset(rand.nextDouble() * size.width, rand.nextDouble() * size.height),
        rand.nextDouble() * 0.8,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_GrainBgPainter old) => false;
}
