import 'package:flutter/material.dart';

class GamificationCard extends StatelessWidget {
  const GamificationCard({
    super.key,
    required this.history,
    required this.dailyGoal,
    required this.currentStreak,
  });

  final Map<String, int> history;
  final int dailyGoal;
  final int currentStreak;

  static const Color _cyan = Color(0xFF49C8FF);
  static const Color _card = Color(0xFF102A4A);
  static const Color _green = Color(0xFF72E081);

  int get _completedDays {
    if (dailyGoal <= 0) return 0;
    return history.values.where((amount) => amount >= dailyGoal).length;
  }

  int get _xp => _completedDays * 25;
  int get _level => (_xp ~/ 100) + 1;
  int get _xpIntoLevel => _xp % 100;

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final todayIntake = history[_dateKey(DateTime.now())] ?? 0;
    final todayComplete = dailyGoal > 0 && todayIntake >= dailyGoal;

    final nextMilestone = currentStreak < 3
        ? 3
        : currentStreak < 7
        ? 7
        : currentStreak < 14
        ? 14
        : 30;
    final daysRemaining = (nextMilestone - currentStreak).clamp(
      0,
      nextMilestone,
    );

    final achievements = <_Achievement>[
      _Achievement(
        'First Drop',
        'Complete your daily goal once',
        Icons.water_drop_rounded,
        _completedDays >= 1,
      ),
      _Achievement(
        '3-Day Flow',
        'Reach a 3-day streak',
        Icons.local_fire_department_rounded,
        currentStreak >= 3,
      ),
      _Achievement(
        'Week of Wins',
        'Reach a 7-day streak',
        Icons.emoji_events_rounded,
        currentStreak >= 7,
      ),
      _Achievement(
        'Hydration Hero',
        'Complete your goal 10 times',
        Icons.workspace_premium_rounded,
        _completedDays >= 10,
      ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _cyan.withValues(alpha: 0.22)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            _cyan.withValues(alpha: 0.10),
            _card,
            const Color(0xFF0B2040),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _cyan.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: _cyan),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Hydration Journey',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Every completed goal earns progress',
                      style: TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: _cyan.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'LVL $_level',
                  style: const TextStyle(
                    color: _cyan,
                    fontWeight: FontWeight.w900,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Icon(
                Icons.stars_rounded,
                color: Color(0xFFFFD166),
                size: 25,
              ),
              const SizedBox(width: 8),
              Text(
                '$_xp XP',
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const Spacer(),
              Text(
                '$_xpIntoLevel / 100 to next level',
                style: const TextStyle(color: Colors.white54, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(end: _xpIntoLevel / 100),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                backgroundColor: Colors.white10,
                valueColor: const AlwaysStoppedAnimation<Color>(_cyan),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: todayComplete
                  ? _green.withValues(alpha: 0.10)
                  : Colors.white.withValues(alpha: 0.035),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Icon(
                  todayComplete
                      ? Icons.check_circle_rounded
                      : Icons.local_fire_department_rounded,
                  color: todayComplete ? _green : const Color(0xFFFFB454),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    todayComplete
                        ? 'Today’s goal complete — you earned 25 XP!'
                        : '$daysRemaining more day${daysRemaining == 1 ? '' : 's'} to your next streak milestone',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'ACHIEVEMENTS',
            style: TextStyle(
              color: Colors.white54,
              fontSize: 11,
              letterSpacing: 1.3,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: achievements.map(_buildAchievement).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievement(_Achievement achievement) {
    return Container(
      width: 132,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: achievement.unlocked
            ? _cyan.withValues(alpha: 0.12)
            : Colors.black.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: achievement.unlocked
              ? _cyan.withValues(alpha: 0.35)
              : Colors.white10,
        ),
      ),
      child: Opacity(
        opacity: achievement.unlocked ? 1 : 0.48,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              achievement.icon,
              color: achievement.unlocked ? _cyan : Colors.white54,
              size: 23,
            ),
            const SizedBox(height: 8),
            Text(
              achievement.title,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
            const SizedBox(height: 3),
            Text(
              achievement.unlocked ? 'Unlocked' : achievement.description,
              style: const TextStyle(color: Colors.white60, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _Achievement {
  const _Achievement(this.title, this.description, this.icon, this.unlocked);

  final String title;
  final String description;
  final IconData icon;
  final bool unlocked;
}
