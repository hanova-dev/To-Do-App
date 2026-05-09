// lib/shared/widgets/empty_state.dart
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';

/// Animated empty state with floating 3D checklist illustration.
class EmptyState extends StatefulWidget {
  final String? message;
  final String? hint;

  const EmptyState({super.key, this.message, this.hint});

  @override
  State<EmptyState> createState() => _EmptyStateState();
}

class _EmptyStateState extends State<EmptyState>
    with SingleTickerProviderStateMixin {
  late AnimationController _floatController;
  late Animation<double> _floatAnim;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);

    _floatAnim = Tween<double>(begin: -8, end: 8).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 3D floating illustration
            AnimatedBuilder(
              animation: _floatAnim,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, _floatAnim.value),
                child: child,
              ),
              child: _buildIllustration(),
            ),

            const SizedBox(height: AppSizes.xl),

            // Title
            Text(
              widget.message ?? AppStrings.noTasks,
              style: GoogleFonts.playfairDisplay(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: AppColors.softWhite,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.2),

            const SizedBox(height: AppSizes.sm),

            // Hint
            Text(
              widget.hint ?? AppStrings.noTasksHint,
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ).animate().fadeIn(delay: 400.ms),
          ],
        ),
      ).animate().fadeIn(duration: 600.ms).slideY(begin: 0.1, curve: Curves.easeOut),
    );
  }

  Widget _buildIllustration() {
    return SizedBox(
      width: 140,
      height: 140,
      child: CustomPaint(
        painter: _ChecklistPainter(),
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms)
        .rotate(begin: -0.05, end: 0, duration: 800.ms, curve: Curves.elasticOut);
  }
}

/// Draws a stylized floating checklist with gold accents.
class _ChecklistPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // ── Outer glow circle ───────────────────────────────────────────────────
    final glowPaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy), 65, glowPaint);

    // ── Gold ring ────────────────────────────────────────────────────────────
    final ringPaint = Paint()
      ..color = AppColors.gold.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(Offset(cx, cy), 58, ringPaint);

    // ── Paper card shadow ────────────────────────────────────────────────────
    final shadowRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx + 3, cy + 5), width: 80, height: 96),
      const Radius.circular(10),
    );
    canvas.drawRRect(shadowRect,
        Paint()..color = Colors.black.withValues(alpha: 0.3));

    // ── Paper card ───────────────────────────────────────────────────────────
    final cardRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: 80, height: 96),
      const Radius.circular(10),
    );
    final cardPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          AppColors.navyElevated,
          AppColors.navyLight,
        ],
      ).createShader(Rect.fromCenter(
          center: Offset(cx, cy), width: 80, height: 96));
    canvas.drawRRect(cardRect, cardPaint);

    // Card border (gold glow)
    canvas.drawRRect(
        cardRect,
        Paint()
          ..color = AppColors.gold.withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2);

    // ── Checklist items ──────────────────────────────────────────────────────
    _drawCheckItem(canvas, cx, cy, offset: -30, checked: true);
    _drawCheckItem(canvas, cx, cy, offset: -10, checked: true);
    _drawCheckItem(canvas, cx, cy, offset: 10, checked: false);
    _drawCheckItem(canvas, cx, cy, offset: 30, checked: false);

    // ── Top clip ribbon (gold) ───────────────────────────────────────────────
    final ribbonPaint = Paint()..color = AppColors.gold;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(cx, cy - 48), width: 24, height: 8),
        const Radius.circular(4),
      ),
      ribbonPaint,
    );
  }

  void _drawCheckItem(Canvas canvas, double cx, double cy,
      {required double offset, required bool checked}) {
    final y = cy + offset;

    // Circle checkbox
    final circPaint = Paint()
      ..style = checked ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = checked ? AppColors.gold : AppColors.textHint;
    canvas.drawCircle(Offset(cx - 25, y), 5, circPaint);

    // Checkmark
    if (checked) {
      final checkPaint = Paint()
        ..color = AppColors.navy
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final path = Path()
        ..moveTo(cx - 28, y)
        ..lineTo(cx - 25.5, y + 2.5)
        ..lineTo(cx - 22, y - 2.5);
      canvas.drawPath(path, checkPaint);
    }

    // Line (task text representation)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - 15, y - 3, checked ? 28 : 32, 6),
        const Radius.circular(3),
      ),
      Paint()
        ..color = checked
            ? AppColors.textHint.withValues(alpha: 0.4)
            : AppColors.textSecondary.withValues(alpha: 0.6),
    );

    // Strikethrough for checked items
    if (checked) {
      canvas.drawLine(
        Offset(cx - 15, y),
        Offset(cx + 13, y),
        Paint()
          ..color = AppColors.textHint.withValues(alpha: 0.4)
          ..strokeWidth = 1,
      );
    }
  }

  @override
  bool shouldRepaint(_ChecklistPainter old) => false;
}

