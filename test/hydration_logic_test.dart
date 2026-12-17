import 'package:flutter_test/flutter_test.dart';
// If your pubspec.yaml `name:` is different from droplet_test, update this import line.
import 'package:droplet_test/models/hydration_data.dart';

String _formatDateKey(DateTime date) {
  final local = DateTime(date.year, date.month, date.day);
  return '${local.year.toString().padLeft(4, '0')}-'
      '${local.month.toString().padLeft(2, '0')}-'
      '${local.day.toString().padLeft(2, '0')}';
}

void main() {
  group('HydrationData logic', () {
    test('calculates todayIntake, todayProgress, remaining, and todayGlasses accurately', () {
      final todayKey = _formatDateKey(DateTime.now());
      final data = HydrationData.defaults().copyWith(
        dailyGoal: 2000,
        glassSize: 250,
        history: {todayKey: 1000},
      );

      expect(data.todayIntake, equals(1000));
      expect(data.todayProgress, equals(0.5));
      expect(data.remaining, equals(1000));
      expect(data.todayGlasses, equals(4));
    });

    test('clamps todayProgress at 1.0 and remaining at 0 when goal is exceeded', () {
      final todayKey = _formatDateKey(DateTime.now());
      final data = HydrationData.defaults().copyWith(
        dailyGoal: 2000,
        history: {todayKey: 2500},
      );

      expect(data.todayProgress, equals(1.0));
      expect(data.remaining, equals(0));
    });

    test('calculates currentStreak for consecutive days meeting the daily goal', () {
      final now = DateTime.now();
      final today = _formatDateKey(now);
      final yesterday = _formatDateKey(now.subtract(const Duration(days: 1)));
      final twoDaysAgo = _formatDateKey(now.subtract(const Duration(days: 2)));
      final threeDaysAgo = _formatDateKey(now.subtract(const Duration(days: 3)));

      final data = HydrationData.defaults().copyWith(
        dailyGoal: 2500,
        history: {
          today: 2500,
          yesterday: 2600,
          twoDaysAgo: 2500,
          threeDaysAgo: 1000, // below goal, so streak stops before this day
        },
      );

      expect(data.currentStreak, equals(3));
    });

    test('returns 0 streak when today goal is not met yet', () {
      final now = DateTime.now();
      final today = _formatDateKey(now);
      final yesterday = _formatDateKey(now.subtract(const Duration(days: 1)));

      final data = HydrationData.defaults().copyWith(
        dailyGoal: 2500,
        history: {
          today: 1500,
          yesterday: 2500,
        },
      );

      expect(data.currentStreak, equals(0));
    });
  });
}