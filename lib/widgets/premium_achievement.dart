
import 'package:flutter/material.dart';

class PremiumAchievement extends StatefulWidget {
  final String title;
  final String message;
  final IconData icon;
  final VoidCallback? onClose;

  const PremiumAchievement({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.emoji_events_rounded,
    this.onClose,
  });

  @override
  State<PremiumAchievement> createState() =>
      _PremiumAchievementState();
}

class _PremiumAchievementState extends State<PremiumAchievement>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;
  late final Animation<double> _fade;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _scale = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: ScaleTransition(
        scale: _scale,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF102C54),
                  Color(0xFF087EAC),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF00C2FF).withValues(alpha: 0.25),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  widget.icon,
                  size: 58,
                  color: const Color(0xFFFFD166),
                ),
                const SizedBox(height: 14),
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: widget.onClose ??
                      () => Navigator.of(context).maybePop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF00C2FF),
                    foregroundColor: const Color(0xFF06213D),
                  ),
                  child: const Text('Awesome!'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Show this after a genuine achievement or level-up.
Future<void> showPremiumAchievement(
  BuildContext context, {
  required String title,
  required String message,
  IconData icon = Icons.emoji_events_rounded,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: PremiumAchievement(
        title: title,
        message: message,
        icon: icon,
      ),
    ),
  );
}
