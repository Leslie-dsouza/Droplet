
class ReminderSchedule {
  final int startHour;
  final int endHour;
  final int intervalMinutes;
  final int quietStartHour;
  final int quietEndHour;

  const ReminderSchedule({
    this.startHour = 8,
    this.endHour = 22,
    this.intervalMinutes = 120,
    this.quietStartHour = 22,
    this.quietEndHour = 8,
  });

  bool isQuietTime(DateTime time) {
    final hour = time.hour;

    if (quietStartHour == quietEndHour) return false;

    if (quietStartHour < quietEndHour) {
      return hour >= quietStartHour && hour < quietEndHour;
    }

    // Quiet hours cross midnight, e.g. 22:00 to 08:00.
    return hour >= quietStartHour || hour < quietEndHour;
  }

  DateTime? nextReminder(DateTime now) {
    if (intervalMinutes <= 0) return null;

    var candidate = now.add(
      Duration(minutes: intervalMinutes),
    );

    for (var i = 0; i < 100; i++) {
      final inActiveHours =
          candidate.hour >= startHour &&
          candidate.hour < endHour;

      if (inActiveHours && !isQuietTime(candidate)) {
        return candidate;
      }

      // Try the next interval, up to roughly 8 days.
      candidate = candidate.add(
        Duration(minutes: intervalMinutes),
      );
    }

    return null;
  }

  DateTime snoozeUntil(
    DateTime now, {
    int minutes = 15,
  }) {
    final safeMinutes = minutes < 1 ? 1 : minutes;
    return now.add(Duration(minutes: safeMinutes));
  }
}
