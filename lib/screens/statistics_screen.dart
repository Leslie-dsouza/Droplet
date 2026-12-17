import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/hydration_data.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({
    super.key,
    required this.data,
  });

  final HydrationData data;

  @override
  Widget build(BuildContext context) {
    final values = _getWeekValues();
    final average = _average(values);
    final completedDays =
        values.where((value) => value >= data.dailyGoal).length;
    final completion =
        values.isEmpty ? 0 : ((completedDays / values.length) * 100).round();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
        children: [
          const Text(
            'Your Progress',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Track your hydration journey',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  title: 'Average',
                  value: '${(average / 1000).toStringAsFixed(1)} L',
                  icon: Icons.water_drop_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  title: 'Completion',
                  value: '$completion%',
                  icon: Icons.track_changes_rounded,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  title: 'Goal',
                  value: '${(data.dailyGoal / 1000).toStringAsFixed(1)} L',
                  icon: Icons.flag_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _WeeklyChart(
            values: values,
            goal: data.dailyGoal,
          ),
          const SizedBox(height: 18),
          _InsightCard(
            average: average,
            goal: data.dailyGoal,
            completedDays: completedDays,
          ),
          const SizedBox(height: 18),
          _HistoryCard(data: data),
        ],
      ),
    );
  }

  List<int> _getWeekValues() {
    final today = DateTime.now();
    final monday = today.subtract(
      Duration(days: today.weekday - 1),
    );

    return List.generate(7, (index) {
      final date = monday.add(Duration(days: index));
      final key =
          '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';

      return data.history[key] ?? 0;
    });
  }

  int _average(List<int> values) {
    if (values.isEmpty) {
      return 0;
    }

    final total = values.fold<int>(
      0,
      (sum, value) => sum + value,
    );

    return (total / values.length).round();
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 104,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF102A4A),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: const Color(0xFF49C8FF),
            size: 20,
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({
    required this.values,
    required this.goal,
  });

  final List<int> values;
  final int goal;

  @override
  Widget build(BuildContext context) {
    var maximum = goal;

    for (final value in values) {
      maximum = math.max(maximum, value);
    }

    maximum = math.max(maximum, 1);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFF102A4A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Weekly hydration',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                'Last 7 days',
                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // The chart is deliberately contained inside a fixed-height box.
          // This prevents the old 2px bottom overflow.
          SizedBox(
            height: 210,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 38,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${(maximum / 1000).toStringAsFixed(1)}L',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                        ),
                      ),
                      Text(
                        '${(goal / 1000).toStringAsFixed(1)}L',
                        style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 10,
                        ),
                      ),
                      const Text(
                        '0.0L',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final chartHeight = constraints.maxHeight;

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: List.generate(7, (index) {
                                final value = values[index];
                                final ratio =
                                    (value / maximum).clamp(0.0, 1.0);
                                final barHeight =
                                    math.max(3.0, chartHeight * ratio);
                                final reached =
                                    value >= goal && value > 0;

                                return Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                    ),
                                    child: Align(
                                      alignment: Alignment.bottomCenter,
                                      child: AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 450,
                                        ),
                                        curve: Curves.easeOutCubic,
                                        height: barHeight,
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: reached
                                                ? const [
                                                    Color(0xFF72E081),
                                                    Color(0xFF35C84B),
                                                  ]
                                                : const [
                                                    Color(0xFF49C8FF),
                                                    Color(0xFF238BFF),
                                                  ],
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 18,
                        child: Row(
                          children: const [
                            Expanded(child: _DayLabel('M')),
                            Expanded(child: _DayLabel('T')),
                            Expanded(child: _DayLabel('W')),
                            Expanded(child: _DayLabel('T')),
                            Expanded(child: _DayLabel('F')),
                            Expanded(child: _DayLabel('S')),
                            Expanded(child: _DayLabel('S')),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DayLabel extends StatelessWidget {
  const _DayLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    required this.average,
    required this.goal,
    required this.completedDays,
  });

  final int average;
  final int goal;
  final int completedDays;

  @override
  Widget build(BuildContext context) {
    final ratio = goal == 0 ? 0.0 : average / goal;

    String message;

    if (ratio >= 1) {
      message =
          'You are meeting your hydration goal consistently. Keep it up! 💧';
    } else if (ratio >= 0.75) {
      message =
          'You are getting close to your target. A few extra sips can help.';
    } else {
      message =
          'Try spreading your drinks throughout the day for a steadier pace.';
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF102A4A),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF49C8FF).withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Color(0xFF49C8FF),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Hydration insight',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white60,
                    height: 1.4,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$completedDays of 7 days reached your goal',
                  style: const TextStyle(
                    color: Color(0xFF8DB5DA),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({
    required this.data,
  });

  final HydrationData data;

  @override
  Widget build(BuildContext context) {
    final entries = data.history.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));

    final recent = entries.take(7).toList();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF102A4A),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent history',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          if (recent.isEmpty)
            const Text(
              'Your hydration history will appear here.',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 13,
              ),
            )
          else
            ...recent.map(
              (entry) {
                final amount = entry.value;
                final percent = data.dailyGoal == 0
                    ? 0
                    : ((amount / data.dailyGoal) * 100).round();

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.water_drop_rounded,
                        color: Color(0xFF49C8FF),
                        size: 18,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          _formatDate(entry.key),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${(amount / 1000).toStringAsFixed(1)} L',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 45,
                        child: Text(
                          '$percent%',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            color: Color(0xFF8DB5DA),
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  String _formatDate(String key) {
    final parts = key.split('-');

    if (parts.length != 3) {
      return key;
    }

    return '${parts[2]}/${parts[1]}';
  }
}
