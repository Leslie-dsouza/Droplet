import 'package:flutter/material.dart';

import '../widgets/next_button.dart';

class GoalSetupScreen extends StatefulWidget {
  const GoalSetupScreen({
    super.key,
    required this.initialGoal,
    required this.initialGlassSize,
    required this.onContinue,
  });

  final int initialGoal;
  final int initialGlassSize;
  final void Function(int goal, int glassSize) onContinue;

  @override
  State<GoalSetupScreen> createState() => _GoalSetupScreenState();
}

class _GoalSetupScreenState extends State<GoalSetupScreen> {
  late double _goal;
  late int _glassSize;

  @override
  void initState() {
    super.initState();
    _goal = widget.initialGoal.toDouble();
    _glassSize = widget.initialGlassSize;
  }

  @override
  Widget build(BuildContext context) {
    final goal = _goal.round();
    final glasses = (goal / _glassSize).ceil();

    return Scaffold(
      appBar: AppBar(title: const Text('Your hydration goal')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const SizedBox(height: 20),
          const Icon(
            Icons.track_changes_rounded,
            size: 72,
            color: Color(0xFF49C8FF),
          ),
          const SizedBox(height: 20),
          const Text(
            'How much water do you want to drink?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          const Text(
            'Choose a goal that works for your daily routine.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54),
          ),
          const SizedBox(height: 38),
          Center(
            child: Text(
              '$goal ml',
              style: const TextStyle(
                fontSize: 42,
                fontWeight: FontWeight.w900,
                color: Color(0xFF49C8FF),
              ),
            ),
          ),
          Slider(
            min: 1000,
            max: 4000,
            divisions: 30,
            value: _goal,
            onChanged: (value) => setState(() => _goal = value),
          ),
          const SizedBox(height: 25),
          const Text(
            'Glass size',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [150, 200, 250, 300, 350, 400].map((size) {
              final selected = size == _glassSize;
              return ChoiceChip(
                label: Text('$size ml'),
                selected: selected,
                onSelected: (_) => setState(() => _glassSize = size),
              );
            }).toList(),
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFF102A4A),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.local_drink_rounded,
                  color: Color(0xFF49C8FF),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'That is about $glasses glasses per day.',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 35),
          AnimatedButton(
            text: 'Continue',
            icon: Icons.arrow_forward_rounded,
            onPressed: () => widget.onContinue(goal, _glassSize),
          ),
        ],
      ),
    );
  }
}
