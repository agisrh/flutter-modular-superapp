import 'dart:math' as math;

import 'package:core_ui/core_ui.dart';
import 'package:flutter/material.dart';
import 'package:home/src/l10n/home_l10n_extension.dart';

/// Circular 360° storage gauge displaying remaining capacity inside the ring.
class DeviceStorageDonut extends StatelessWidget {
  const DeviceStorageDonut({
    super.key,
    required this.freeGbLabel,
    required this.usedRatio,
    required this.isCritical,
  });

  final String freeGbLabel;
  final double usedRatio;
  final bool isCritical;

  static const double _size = 92;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final activeColor = isCritical ? AppColors.red.main : AppColors.brand.blue;

    return SizedBox(
      width: _size,
      height: _size,
      child: CustomPaint(
        painter: _CircleDonutPainter(
          progress: usedRatio,
          trackColor: AppColors.surface.field,
          activeColor: activeColor,
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    freeGbLabel,
                    style: textTheme.titleSmall?.copyWith(
                      color: isCritical ? AppColors.red.text : AppColors.ink.c900,
                      fontWeight: FontWeight.w700,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    context.l10n.homeStorageLeftLabel,
                    style: textTheme.bodySmall?.copyWith(
                      color: AppColors.ink.c500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CircleDonutPainter extends CustomPainter {
  const _CircleDonutPainter({
    required this.progress,
    required this.trackColor,
    required this.activeColor,
  });

  final double progress;
  final Color trackColor;
  final Color activeColor;

  static const double _strokeWidth = 8.5;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - _strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = _strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    final sweepAngle = (math.pi * 2) * progress.clamp(0.0, 1.0);
    if (sweepAngle > 0) {
      final activePaint = Paint()
        ..color = activeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = _strokeWidth
        ..strokeCap = StrokeCap.round;

      canvas.drawArc(rect, -math.pi / 2, sweepAngle, false, activePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CircleDonutPainter oldDelegate) {
    return progress != oldDelegate.progress ||
        trackColor != oldDelegate.trackColor ||
        activeColor != oldDelegate.activeColor;
  }
}
