class DrinkLog {
  const DrinkLog({
    required this.id,
    required this.amountMl,
    required this.timestamp,
  });

  final String id;
  final int amountMl;
  final DateTime timestamp;

  Map<String, dynamic> toJson() => {
    'id': id,
    'amountMl': amountMl,
    'timestamp': timestamp.toIso8601String(),
  };

  factory DrinkLog.fromJson(Map<String, dynamic> json) {
    return DrinkLog(
      id:
          json['id']?.toString() ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      amountMl: (json['amountMl'] as num?)?.toInt() ?? 0,
      timestamp:
          DateTime.tryParse(json['timestamp']?.toString() ?? '') ??
          DateTime.now(),
    );
  }
}

class ReminderRule {
  const ReminderRule({
    required this.id,
    required this.hour,
    required this.minute,
    required this.enabled,
    required this.weekdays,
    this.label = 'Hydration reminder',
  });

  final int id;
  final int hour;
  final int minute;
  final bool enabled;
  final List<int> weekdays; // 1 = Monday ... 7 = Sunday. Empty = every day.
  final String label;

  ReminderRule copyWith({
    int? hour,
    int? minute,
    bool? enabled,
    List<int>? weekdays,
    String? label,
  }) {
    return ReminderRule(
      id: id,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      enabled: enabled ?? this.enabled,
      weekdays: List<int>.from(weekdays ?? this.weekdays),
      label: label ?? this.label,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'hour': hour,
    'minute': minute,
    'enabled': enabled,
    'weekdays': weekdays,
    'label': label,
  };

  factory ReminderRule.fromJson(Map<String, dynamic> json) {
    final rawDays = json['weekdays'];
    final days = rawDays is List
        ? rawDays
              .whereType<num>()
              .map((e) => e.toInt())
              .where((e) => e >= 1 && e <= 7)
              .toList()
        : <int>[];
    return ReminderRule(
      id:
          (json['id'] as num?)?.toInt() ??
          DateTime.now().microsecondsSinceEpoch,
      hour: ((json['hour'] as num?)?.toInt() ?? 9).clamp(0, 23).toInt(),
      minute: ((json['minute'] as num?)?.toInt() ?? 0).clamp(0, 59).toInt(),
      enabled: json['enabled'] as bool? ?? true,
      weekdays: days,
      label: json['label']?.toString() ?? 'Hydration reminder',
    );
  }
}

class HydrationData {
  const HydrationData({
    required this.dailyGoal,
    required this.glassSize,
    required this.remindersEnabled,
    required this.setupComplete,
    required this.history,
    required this.logs,
    required this.reminders,
    required this.quietStartMinutes,
    required this.quietEndMinutes,
    required this.unit,
    required this.language,
    required this.smartReminders,
    required this.reminderSound,
    required this.customCups,
  });

  final int dailyGoal;
  final int glassSize;
  final bool remindersEnabled;
  final bool setupComplete;
  final Map<String, int> history;
  final List<DrinkLog> logs;
  final List<ReminderRule> reminders;
  final int quietStartMinutes;
  final int quietEndMinutes;
  final String unit;
  final String language;
  final bool smartReminders;
  final bool reminderSound;
  final List<int> customCups;

  factory HydrationData.defaults() {
    return const HydrationData(
      dailyGoal: 2500,
      glassSize: 250,
      remindersEnabled: true,
      setupComplete: false,
      history: {},
      logs: [],
      reminders: [
        ReminderRule(id: 1, hour: 8, minute: 0, enabled: true, weekdays: []),
        ReminderRule(id: 2, hour: 10, minute: 0, enabled: true, weekdays: []),
        ReminderRule(id: 3, hour: 12, minute: 0, enabled: true, weekdays: []),
        ReminderRule(id: 4, hour: 14, minute: 0, enabled: true, weekdays: []),
        ReminderRule(id: 5, hour: 16, minute: 0, enabled: true, weekdays: []),
        ReminderRule(id: 6, hour: 18, minute: 0, enabled: true, weekdays: []),
      ],
      quietStartMinutes: 22 * 60,
      quietEndMinutes: 6 * 60 + 30,
      unit: 'ml',
      language: 'English',
      smartReminders: false,
      reminderSound: true,
      customCups: [150, 200, 250, 300, 350, 400, 500, 750, 1000],
    );
  }

  String get todayKey => _dateKey(DateTime.now());

  int get todayIntake => history[todayKey] ?? 0;

  double get todayProgress {
    if (dailyGoal <= 0) return 0;
    return (todayIntake / dailyGoal).clamp(0.0, 1.0);
  }

  int get remaining => (dailyGoal - todayIntake).clamp(0, dailyGoal).toInt();

  int get todayGlasses =>
      glassSize <= 0 ? 0 : (todayIntake / glassSize).round();

  List<DrinkLog> get todayLogs {
    final start = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    final end = start.add(const Duration(days: 1));
    return logs
        .where(
          (log) =>
              !log.timestamp.isBefore(start) && log.timestamp.isBefore(end),
        )
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  int get currentStreak {
    var streak = 0;
    var date = DateTime.now();
    while (true) {
      final key = _dateKey(date);
      if ((history[key] ?? 0) < dailyGoal) break;
      streak++;
      date = date.subtract(const Duration(days: 1));
      if (streak > 3650) break;
    }
    return streak;
  }

  HydrationData copyWith({
    int? dailyGoal,
    int? glassSize,
    bool? remindersEnabled,
    bool? setupComplete,
    Map<String, int>? history,
    List<DrinkLog>? logs,
    List<ReminderRule>? reminders,
    int? quietStartMinutes,
    int? quietEndMinutes,
    String? unit,
    String? language,
    bool? smartReminders,
    bool? reminderSound,
    List<int>? customCups,
  }) {
    return HydrationData(
      dailyGoal: dailyGoal ?? this.dailyGoal,
      glassSize: glassSize ?? this.glassSize,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      setupComplete: setupComplete ?? this.setupComplete,
      history: Map<String, int>.from(history ?? this.history),
      logs: List<DrinkLog>.from(logs ?? this.logs),
      reminders: List<ReminderRule>.from(reminders ?? this.reminders),
      quietStartMinutes: quietStartMinutes ?? this.quietStartMinutes,
      quietEndMinutes: quietEndMinutes ?? this.quietEndMinutes,
      unit: unit ?? this.unit,
      language: language ?? this.language,
      smartReminders: smartReminders ?? this.smartReminders,
      reminderSound: reminderSound ?? this.reminderSound,
      customCups: List<int>.from(customCups ?? this.customCups),
    );
  }

  Map<String, dynamic> toJson() => {
    'dailyGoal': dailyGoal,
    'glassSize': glassSize,
    'remindersEnabled': remindersEnabled,
    'setupComplete': setupComplete,
    'history': history,
    'logs': logs.map((e) => e.toJson()).toList(),
    'reminders': reminders.map((e) => e.toJson()).toList(),
    'quietStartMinutes': quietStartMinutes,
    'quietEndMinutes': quietEndMinutes,
    'unit': unit,
    'language': language,
    'smartReminders': smartReminders,
    'reminderSound': reminderSound,
    'customCups': customCups,
  };

  factory HydrationData.fromJson(Map<String, dynamic> json) {
    final rawHistory = json['history'];
    final parsedHistory = <String, int>{};
    if (rawHistory is Map) {
      for (final entry in rawHistory.entries) {
        if (entry.value is num)
          parsedHistory[entry.key.toString()] = (entry.value as num).toInt();
      }
    }

    final rawLogs = json['logs'];
    final parsedLogs = rawLogs is List
        ? rawLogs
              .whereType<Map>()
              .map((e) => DrinkLog.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : <DrinkLog>[];

    final rawReminders = json['reminders'];
    final parsedReminders = rawReminders is List
        ? rawReminders
              .whereType<Map>()
              .map((e) => ReminderRule.fromJson(Map<String, dynamic>.from(e)))
              .toList()
        : HydrationData.defaults().reminders;

    final rawCups = json['customCups'];
    final cups = rawCups is List
        ? rawCups
              .whereType<num>()
              .map((e) => e.toInt())
              .where((e) => e > 0)
              .toSet()
              .toList()
        : HydrationData.defaults().customCups;

    return HydrationData(
      dailyGoal: (json['dailyGoal'] as num?)?.toInt() ?? 2500,
      glassSize: (json['glassSize'] as num?)?.toInt() ?? 250,
      remindersEnabled: json['remindersEnabled'] as bool? ?? true,
      setupComplete: json['setupComplete'] as bool? ?? false,
      history: parsedHistory,
      logs: parsedLogs,
      reminders: parsedReminders,
      quietStartMinutes: (json['quietStartMinutes'] as num?)?.toInt() ?? 1320,
      quietEndMinutes: (json['quietEndMinutes'] as num?)?.toInt() ?? 390,
      unit: json['unit']?.toString() ?? 'ml',
      language: json['language']?.toString() ?? 'English',
      smartReminders: json['smartReminders'] as bool? ?? false,
      reminderSound: json['reminderSound'] as bool? ?? true,
      customCups: cups,
    );
  }

  static String _dateKey(DateTime date) {
    final local = DateTime(date.year, date.month, date.day);
    return '${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
  }
}
