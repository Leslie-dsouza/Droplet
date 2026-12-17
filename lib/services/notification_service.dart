import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/hydration_data.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (kIsWeb || _initialized) return;
    tz.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.requestNotificationsPermission();
    _initialized = true;
  }

  Future<void> reschedule(HydrationData data) async {
    if (kIsWeb) return;
    await initialize();
    await _plugin.cancelAll();
    if (!data.remindersEnabled) return;

    for (final rule in data.reminders.where((r) => r.enabled)) {
      if (_isQuietTime(
        rule.hour * 60 + rule.minute,
        data.quietStartMinutes,
        data.quietEndMinutes,
      ))
        continue;
      if (rule.weekdays.isEmpty) {
        await _scheduleDaily(rule, data);
      } else {
        for (final day in rule.weekdays) {
          await _scheduleWeekly(rule, day, data);
        }
      }
    }

    if (data.smartReminders) {
      await _scheduleSmartReminder(data);
    }
  }

  Future<void> _scheduleDaily(ReminderRule rule, HydrationData data) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      rule.hour,
      rule.minute,
    );
    if (!scheduled.isAfter(now))
      scheduled = scheduled.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      rule.id,
      'Time for a sip 💧',
      rule.label,
      scheduled,
      _details(data),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> _scheduleWeekly(
    ReminderRule rule,
    int weekday,
    HydrationData data,
  ) async {
    final now = tz.TZDateTime.now(tz.local);
    var days = (weekday - now.weekday) % 7;
    if (days < 0) days += 7;
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      rule.hour,
      rule.minute,
    ).add(Duration(days: days));
    if (!scheduled.isAfter(now))
      scheduled = scheduled.add(const Duration(days: 7));
    await _plugin.zonedSchedule(
      rule.id * 10 + weekday,
      'Time for a sip 💧',
      rule.label,
      scheduled,
      _details(data),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  Future<void> _scheduleSmartReminder(HydrationData data) async {
    final now = DateTime.now();
    final elapsedMinutes = now.hour * 60 + now.minute;
    if (_isQuietTime(
      elapsedMinutes,
      data.quietStartMinutes,
      data.quietEndMinutes,
    ))
      return;

    final activeStart = data.quietEndMinutes;
    final activeEnd = data.quietStartMinutes;
    final end = activeEnd > activeStart ? activeEnd : activeEnd + 24 * 60;
    final current = elapsedMinutes < activeStart
        ? elapsedMinutes + 24 * 60
        : elapsedMinutes;
    final activeTotal = max(1, end - activeStart);
    final elapsed = (current - activeStart).clamp(0, activeTotal);
    final expected = (data.dailyGoal * elapsed / activeTotal).round();

    if (data.todayIntake < expected - data.glassSize ~/ 2) {
      final target = tz.TZDateTime.now(tz.local)
          .add(const Duration(minutes: 30));
      await _plugin.zonedSchedule(
        9001,
        'Droplet noticed 💙',
        'You are a little behind your hydration pace. A small drink now can help.',
        target,
        _details(data),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  NotificationDetails _details(HydrationData data) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        'droplet_hydration',
        'Droplet Hydration',
        channelDescription: 'Hydration reminders from Droplet',
        importance: Importance.high,
        priority: Priority.high,
        playSound: data.reminderSound,
      ),
      iOS: DarwinNotificationDetails(presentSound: data.reminderSound),
    );
  }

  bool _isQuietTime(int minutes, int start, int end) {
    if (start == end) return false;
    if (start < end) return minutes >= start && minutes < end;
    return minutes >= start || minutes < end;
  }
}
