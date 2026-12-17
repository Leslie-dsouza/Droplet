
class DropletRewards {
  static const int xpPerCompletedDay = 25;
  static const int xpPerLevel = 100;

  static int calculateXp({
    required int completedDays,
  }) {
    return completedDays * xpPerCompletedDay;
  }

  static int calculateLevel(int totalXp) {
    if (totalXp < 0) return 1;
    return (totalXp ~/ xpPerLevel) + 1;
  }

  static int xpIntoCurrentLevel(int totalXp) {
    if (totalXp < 0) return 0;
    return totalXp % xpPerLevel;
  }

  static double levelProgress(int totalXp) {
    return xpIntoCurrentLevel(totalXp) / xpPerLevel;
  }

  static List<String> unlockedStreakBadges(int streak) {
    final badges = <String>[];

    if (streak >= 3) badges.add('3-Day Starter');
    if (streak >= 7) badges.add('7-Day Hydration Hero');
    if (streak >= 14) badges.add('14-Day Water Warrior');
    if (streak >= 30) badges.add('30-Day Droplet Legend');

    return badges;
  }

  static int nextStreakMilestone(int streak) {
    if (streak < 3) return 3;
    if (streak < 7) return 7;
    if (streak < 14) return 14;
    if (streak < 30) return 30;

    return ((streak ~/ 30) + 1) * 30;
  }
}
