
import 'package:flutter/material.dart';
import '../models/droplet_rewards.dart';

class RewardsProgressCard extends StatelessWidget {
  final int totalXp;
  final int currentStreak;

  const RewardsProgressCard({
    super.key,
    required this.totalXp,
    required this.currentStreak,
  });

  @override
  Widget build(BuildContext context) {
    final level = DropletRewards.calculateLevel(totalXp);
    final progress = DropletRewards.levelProgress(totalXp);
    final badges =
        DropletRewards.unlockedStreakBadges(currentStreak);
    final nextMilestone =
        DropletRewards.nextStreakMilestone(currentStreak);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF102C54),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFF00C2FF).withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFF00C2FF),
                child: Icon(
                  Icons.water_drop_rounded,
                  color: Color(0xFF102C54),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Level $level',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '$totalXp XP earned',
                      style: const TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.workspace_premium_rounded,
                color: Color(0xFFFFD166),
                size: 30,
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation(
                Color(0xFF00C2FF),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${(progress * 100).round()}% to Level ${level + 1}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Current streak: $currentStreak days',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            currentStreak >= nextMilestone
                ? 'Milestone reached!'
                : '${nextMilestone - currentStreak} days to your next milestone',
            style: const TextStyle(
              color: Color(0xFF83E5FF),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Your badges',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          if (badges.isEmpty)
            const Text(
              'Keep up your hydration streak to unlock your first badge!',
              style: TextStyle(color: Colors.white70),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: badges.map((badge) {
                return Chip(
                  avatar: const Icon(
                    Icons.verified_rounded,
                    size: 17,
                    color: Color(0xFFFFD166),
                  ),
                  label: Text(badge),
                  backgroundColor: const Color(0xFF19466D),
                  labelStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                  side: BorderSide.none,
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
