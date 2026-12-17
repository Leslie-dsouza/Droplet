import 'package:flutter/material.dart';

class DropletIcon extends StatefulWidget {
  const DropletIcon({
    super.key,
    this.size = 150,
  });

  final double size;

  @override
  State<DropletIcon> createState() => _DropletIconState();
}

class _DropletIconState extends State<DropletIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final float = Curves.easeInOut.transform(_controller.value);
        final offsetY = -8.0 * float;
        final scale = 1.0 + (0.025 * float);

        return Transform.translate(
          offset: Offset(0, offsetY),
          child: Transform.scale(
            scale: scale,
            child: SizedBox(
              width: widget.size * 1.45,
              height: widget.size * 1.45,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: widget.size * 0.92,
                    height: widget.size * 0.92,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF49C8FF).withValues(alpha: 0.24),
                          blurRadius: widget.size * 0.35,
                          spreadRadius: widget.size * 0.05,
                        ),
                      ],
                    ),
                  ),
                  CustomPaint(
                    size: Size.square(widget.size),
                    painter: _DropletPainter(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _DropletPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.50, h * 0.08)
      ..cubicTo(
        w * 0.39,
        h * 0.20,
        w * 0.22,
        h * 0.39,
        w * 0.22,
        h * 0.55,
      )
      ..cubicTo(
        w * 0.22,
        h * 0.75,
        w * 0.35,
        h * 0.88,
        w * 0.50,
        h * 0.96,
      )
      ..cubicTo(
        w * 0.65,
        h * 0.88,
        w * 0.78,
        h * 0.75,
        w * 0.78,
        h * 0.55,
      )
      ..cubicTo(
        w * 0.78,
        h * 0.39,
        w * 0.61,
        h * 0.20,
        w * 0.50,
        h * 0.08,
      )
      ..close();

    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF5EDBFF),
          Color(0xFF22B8E8),
        ],
      ).createShader(Offset.zero & size);

    canvas.drawPath(path, paint);

    final highlight = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.drawCircle(
      Offset(w * 0.40, h * 0.37),
      w * 0.075,
      highlight,
    );

    final eyePaint = Paint()..color = const Color(0xFF06152E);
    canvas.drawCircle(
      Offset(w * 0.41, h * 0.55),
      w * 0.055,
      eyePaint,
    );
    canvas.drawCircle(
      Offset(w * 0.59, h * 0.55),
      w * 0.055,
      eyePaint,
    );

    final whitePaint = Paint()..color = Colors.white;
    canvas.drawCircle(
      Offset(w * 0.395, h * 0.535),
      w * 0.017,
      whitePaint,
    );
    canvas.drawCircle(
      Offset(w * 0.575, h * 0.535),
      w * 0.017,
      whitePaint,
    );

    final smile = Paint()
      ..color = const Color(0xFF06152E)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.018
      ..strokeCap = StrokeCap.round;

    final smilePath = Path()
      ..moveTo(w * 0.43, h * 0.65)
      ..quadraticBezierTo(
        w * 0.50,
        h * 0.72,
        w * 0.57,
        h * 0.65,
      );

    canvas.drawPath(smilePath, smile);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
