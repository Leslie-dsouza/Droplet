import 'dart:math' as math;

import 'package:flutter/material.dart';

class WaterProgress extends StatefulWidget {
  const WaterProgress({
    super.key,
    required this.progress,
    required this.intake,
    required this.goal,
  });

  final double progress;
  final int intake;
  final int goal;

  @override
  State<WaterProgress> createState() => _WaterProgressState();
}

class _WaterProgressState extends State<WaterProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.progress.clamp(0.0, 1.0);

    return SizedBox(
      width: 300,
      height: 300,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(end: progress),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeInOutCubic,
        builder: (context, animatedProgress, _) {
          return AnimatedBuilder(
            animation: _waveController,
            builder: (context, child) {
              return CustomPaint(
                painter: _WaterTankPainter(
                  progress: animatedProgress,
                  wavePhase: _waveController.value * math.pi * 2,
                ),
                child: child,
              );
            },
            child: _TankCenterText(
              intake: widget.intake,
              goal: widget.goal,
            ),
          );
        },
      ),
    );
  }
}

class _TankCenterText extends StatelessWidget {
  const _TankCenterText({
    required this.intake,
    required this.goal,
  });

  final int intake;
  final int goal;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(end: intake.toDouble()),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) {
                return Text(
                  '${value.round()}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                );
              },
            ),
            const SizedBox(height: 8),
            const Text(
              'ml today',
              style: TextStyle(
                color: Colors.white60,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '${goal == 0 ? 0 : (intake / 250).round()}/'
              '${goal == 0 ? 0 : (goal / 250).round()} glasses',
              style: const TextStyle(
                color: Colors.white24,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WaterTankPainter extends CustomPainter {
  _WaterTankPainter({
    required this.progress,
    required this.wavePhase,
  });

  final double progress;
  final double wavePhase;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.width * 0.43;
    final circleRect = Rect.fromCircle(
      center: center,
      radius: radius,
    );

    // Soft outer glow.
    final glow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..color = const Color(0xFF20C9E8).withValues(alpha: 0.10)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14);

    canvas.drawCircle(center, radius, glow);

    // Dark tank interior.
    final tankPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF162E59),
          Color(0xFF10244A),
        ],
      ).createShader(circleRect);

    canvas.drawCircle(center, radius, tankPaint);

    canvas.save();
    canvas.clipPath(
      Path()..addOval(circleRect),
    );

    final top = center.dy - radius;
    final bottom = center.dy + radius;

    // Water rises from the bottom as progress changes.
    final waterHeight = radius * 2 * progress;
    final waterTop = bottom - waterHeight;

    final waveAmplitude = 5.5;
    final waveLength = radius * 1.15;

    final waterPath = Path()
      ..moveTo(center.dx - radius - 10, bottom + 5)
      ..lineTo(center.dx - radius - 10, waterTop);

    for (
      double x = center.dx - radius - 10;
      x <= center.dx + radius + 10;
      x += 3
    ) {
      final y = waterTop +
          math.sin(
                ((x - center.dx) / waveLength) * math.pi * 2 + wavePhase,
              ) *
              waveAmplitude;
      waterPath.lineTo(x, y);
    }

    waterPath
      ..lineTo(center.dx + radius + 10, bottom + 5)
      ..close();

    final waterPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF58B8DC),
          Color(0xFF42A9D2),
        ],
      ).createShader(
        Rect.fromLTRB(
          center.dx - radius,
          waterTop,
          center.dx + radius,
          bottom,
        ),
      );

    canvas.drawPath(waterPath, waterPaint);

    // Second transparent wave gives the water a layered look.
    final highlightPath = Path()
      ..moveTo(center.dx - radius - 10, bottom + 5)
      ..lineTo(center.dx - radius - 10, waterTop + 2);

    for (
      double x = center.dx - radius - 10;
      x <= center.dx + radius + 10;
      x += 3
    ) {
      final y = waterTop +
          2 +
          math.sin(
                ((x - center.dx) / waveLength) * math.pi * 2 +
                    wavePhase +
                    math.pi,
              ) *
              3.0;
      highlightPath.lineTo(x, y);
    }

    highlightPath
      ..lineTo(center.dx + radius + 10, bottom + 5)
      ..close();

    final highlightPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.08);

    canvas.drawPath(highlightPath, highlightPaint);

    canvas.restore();

    // Outer cyan progress ring.
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = const Color(0xFF49C8FF).withValues(alpha: 0.12);

    canvas.drawCircle(center, radius, trackPaint);

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF49C8FF),
          Color(0xFF1FC7D4),
        ],
      ).createShader(circleRect);

    canvas.drawArc(
      circleRect,
      -math.pi / 2,
      math.pi * 2 * progress,
      false,
      ringPaint,
    );

    // Small animated-looking droplet mascot at the top.
    _drawMascot(
      canvas,
      Offset(
        center.dx,
        top + 9,
      ),
      radius,
    );
  }

  void _drawMascot(Canvas canvas, Offset center, double radius) {
    final w = radius * 0.20;
    final h = radius * 0.27;

    final path = Path()
      ..moveTo(center.dx, center.dy - h * 0.62)
      ..cubicTo(
        center.dx - w * 0.95,
        center.dy - h * 0.10,
        center.dx - w * 0.78,
        center.dy + h * 0.55,
        center.dx,
        center.dy + h * 0.68,
      )
      ..cubicTo(
        center.dx + w * 0.78,
        center.dy + h * 0.55,
        center.dx + w * 0.95,
        center.dy - h * 0.10,
        center.dx,
        center.dy - h * 0.62,
      )
      ..close();

    final paint = Paint()
      ..color = const Color(0xFF49C8FF);

    canvas.drawPath(path, paint);

    final eye = Paint()..color = const Color(0xFF06152E);
    canvas.drawCircle(
      Offset(center.dx - w * 0.32, center.dy - h * 0.03),
      w * 0.12,
      eye,
    );
    canvas.drawCircle(
      Offset(center.dx + w * 0.32, center.dy - h * 0.03),
      w * 0.12,
      eye,
    );

    final smile = Paint()
      ..color = const Color(0xFF06152E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    final smilePath = Path()
      ..moveTo(center.dx - w * 0.25, center.dy + h * 0.24)
      ..quadraticBezierTo(
        center.dx,
        center.dy + h * 0.42,
        center.dx + w * 0.25,
        center.dy + h * 0.24,
      );

    canvas.drawPath(smilePath, smile);
  }

  @override
  bool shouldRepaint(covariant _WaterTankPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.wavePhase != wavePhase;
  }
}
