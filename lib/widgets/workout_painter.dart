import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/segment.dart';

class WorkoutPainter extends CustomPainter {
  final List<TimerSegment> allIntervals; // Expanded list (segments * repeats)
  final int activeIntervalIndex;
  final Duration activeIntervalElapsed;
  final Duration totalWorkoutElapsed;

  WorkoutPainter({
    required this.allIntervals,
    required this.activeIntervalIndex,
    required this.activeIntervalElapsed,
    required this.totalWorkoutElapsed,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (allIntervals.isEmpty) return;

    final center = Offset(size.width / 2, size.height / 2);
    final double outerRadius = size.width / 2 - 12;
    final double innerRadius = outerRadius - 32;

    final double totalDurationSec = allIntervals.fold(
      0.0,
      (sum, segment) => sum + segment.duration.inMilliseconds / 1000.0,
    );

    if (totalDurationSec <= 0) return;

    // 1. Draw Background Track Rings (subtle dark styling for both)
    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    
    // Outer track background
    canvas.drawCircle(center, outerRadius, bgPaint);
    
    // Inner track background
    bgPaint.strokeWidth = 18;
    bgPaint.color = Colors.white.withValues(alpha: 0.02);
    canvas.drawCircle(center, innerRadius, bgPaint);

    // 2. Draw Outer Ring Segments
    double currentAngle = -math.pi / 2; // Start at 12 o'clock
    const double gapAngle = 0.02; // Small gap in radians between segments

    // Paint configuration for outer segments
    final activeOuterPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.butt;

    final completedOuterPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.butt;

    for (int i = 0; i < allIntervals.length; i++) {
      final segment = allIntervals[i];
      final double segmentDurationSec = segment.duration.inMilliseconds / 1000.0;
      final double sweepAngle = (segmentDurationSec / totalDurationSec) * (2 * math.pi);

      // Adjust sweep angle slightly to account for the gap (except if the sweep is too small)
      final double adjustedSweepAngle = math.max(0.005, sweepAngle - gapAngle);

      if (i < activeIntervalIndex) {
        // Completely completed interval
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: outerRadius),
          currentAngle,
          adjustedSweepAngle,
          false,
          completedOuterPaint,
        );
      } else if (i > activeIntervalIndex) {
        // Completely remaining interval
        activeOuterPaint.color = segment.color;
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: outerRadius),
          currentAngle,
          adjustedSweepAngle,
          false,
          activeOuterPaint,
        );
      } else {
        // Currently active interval
        final double intervalDurationSec = segment.duration.inMilliseconds / 1000.0;
        final double intervalElapsedSec = activeIntervalElapsed.inMilliseconds / 1000.0;
        final double elapsedFraction = (intervalElapsedSec / intervalDurationSec).clamp(0.0, 1.0);

        final double completedSweep = sweepAngle * elapsedFraction;
        final double remainingSweep = sweepAngle * (1.0 - elapsedFraction);

        // Completed part of current segment (muted)
        if (completedSweep > 0) {
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: outerRadius),
            currentAngle,
            math.max(0.001, completedSweep - (gapAngle / 2)),
            false,
            completedOuterPaint,
          );
        }

        // Remaining part of current segment (colored)
        if (remainingSweep > 0) {
          activeOuterPaint.color = segment.color;
          canvas.drawArc(
            Rect.fromCircle(center: center, radius: outerRadius),
            currentAngle + completedSweep,
            math.max(0.001, remainingSweep - (gapAngle / 2)),
            false,
            activeOuterPaint,
          );
        }
      }

      currentAngle += sweepAngle;
    }

    // 3. Draw Inner Ring (Current Segment Countdown)
    if (activeIntervalIndex < allIntervals.length) {
      final currentSegment = allIntervals[activeIntervalIndex];
      final double intervalDurationSec = currentSegment.duration.inMilliseconds / 1000.0;
      final double intervalElapsedSec = activeIntervalElapsed.inMilliseconds / 1000.0;
      final double elapsedFraction = (intervalElapsedSec / intervalDurationSec).clamp(0.0, 1.0);
      final double remainingFraction = (1.0 - elapsedFraction).clamp(0.0, 1.0);

      if (remainingFraction > 0 && intervalDurationSec > 0) {
        final innerPaint = Paint()
          ..color = currentSegment.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18
          ..strokeCap = StrokeCap.round; // Rounded cap looks premium

        canvas.drawArc(
          Rect.fromCircle(center: center, radius: innerRadius),
          -math.pi / 2 + (elapsedFraction * 2 * math.pi), // Start angle shifts clockwise
          remainingFraction * 2 * math.pi, // Sweep angle
          false,
          innerPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant WorkoutPainter oldDelegate) {
    return oldDelegate.totalWorkoutElapsed != totalWorkoutElapsed ||
        oldDelegate.activeIntervalElapsed != activeIntervalElapsed ||
        oldDelegate.activeIntervalIndex != activeIntervalIndex ||
        oldDelegate.allIntervals.length != allIntervals.length;
  }
}
