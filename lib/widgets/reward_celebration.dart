import 'dart:math' as math;
import 'package:flutter/material.dart';

class RewardCelebration extends StatefulWidget {
  const RewardCelebration({
    super.key,
    required this.visible,
    this.onFinished,
  });

  final bool visible;
  final VoidCallback? onFinished;

  @override
  State<RewardCelebration> createState() => _RewardCelebrationState();
}

class _RewardCelebrationState extends State<RewardCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  final _pieces = List.generate(
    34,
    (index) => _ConfettiPiece(
      seed: index,
      x: (index * 37 % 100) / 100,
      delay: (index % 7) / 7,
      size: 5 + (index % 4) * 2,
      rotation: (index % 2 == 0 ? 1 : -1) * (0.7 + (index % 5) * 0.25),
    ),
  );

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );
  }

  @override
  void didUpdateWidget(covariant RewardCelebration oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.visible && !oldWidget.visible) {
      _controller
        ..reset()
        ..forward().whenCompleteOrCancel(() {
          if (mounted) widget.onFinished?.call();
        });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible) {
      return const SizedBox.shrink();
    }

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _ConfettiPainter(
              progress: _controller.value,
              pieces: _pieces,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _ConfettiPiece {
  const _ConfettiPiece({
    required this.seed,
    required this.x,
    required this.delay,
    required this.size,
    required this.rotation,
  });

  final int seed;
  final double x;
  final double delay;
  final double size;
  final double rotation;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter({
    required this.progress,
    required this.pieces,
  });

  final double progress;
  final List<_ConfettiPiece> pieces;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    for (final piece in pieces) {
      final local = ((progress - piece.delay * 0.18) / 0.82).clamp(0.0, 1.0);

      final startX = size.width * piece.x;
      final startY = size.height * 0.16;
      final spread = (piece.seed % 2 == 0 ? 1 : -1) *
          (25 + (piece.seed % 9) * 9);

      final x = startX +
          spread * math.sin(local * math.pi) +
          math.sin(local * math.pi * 3 + piece.seed) * 9;

      final y = startY +
          local * size.height * (0.48 + (piece.seed % 5) * 0.055);

      final opacity = (1 - local).clamp(0.0, 1.0);
      final paint = Paint()
        ..color = _colors[piece.seed % _colors.length]
            .withValues(alpha: opacity * 0.95);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(piece.rotation * local * math.pi);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: piece.size,
            height: piece.size * 1.7,
          ),
          const Radius.circular(2),
        ),
        paint,
      );
      canvas.restore();
    }
  }

  static const _colors = [
    Color(0xFF49C8FF),
    Color(0xFFFFFFFF),
    Color(0xFF72E6FF),
    Color(0xFF7EE081),
    Color(0xFFFFD166),
  ];

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
