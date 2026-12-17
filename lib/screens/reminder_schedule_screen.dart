import 'package:flutter/material.dart';

import '../models/hydration_data.dart';

class ReminderScheduleScreen extends StatefulWidget {
  const ReminderScheduleScreen({
    super.key,
    required this.data,
    required this.onSave,
  });
  final HydrationData data;
  final Future<void> Function(HydrationData data) onSave;
  @override
  State<ReminderScheduleScreen> createState() => _ReminderScheduleScreenState();
}

class _ReminderScheduleScreenState extends State<ReminderScheduleScreen> {
  late List<ReminderRule> _rules;
  late bool _enabled;
  late bool _sound;
  late bool _smart;

  @override
  void initState() {
    super.initState();
    _rules = List.from(widget.data.reminders);
    _enabled = widget.data.remindersEnabled;
    _sound = widget.data.reminderSound;
    _smart = widget.data.smartReminders;
  }

  Future<void> _persist() async {
    await widget.onSave(
      widget.data.copyWith(
        reminders: _rules,
        remindersEnabled: _enabled,
        reminderSound: _sound,
        smartReminders: _smart,
      ),
    );
  }

  Future<void> _addRule() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked == null) return;
    final nextId = _rules.isEmpty
        ? 1
        : _rules.map((e) => e.id).reduce((a, b) => a > b ? a : b) + 1;
    setState(
      () => _rules.add(
        ReminderRule(
          id: nextId,
          hour: picked.hour,
          minute: picked.minute,
          enabled: true,
          weekdays: [],
        ),
      ),
    );
    await _persist();
  }

  Future<void> _editTime(int index) async {
    final rule = _rules[index];
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: rule.hour, minute: rule.minute),
    );
    if (picked == null) return;
    setState(
      () => _rules[index] = rule.copyWith(
        hour: picked.hour,
        minute: picked.minute,
      ),
    );
    await _persist();
  }

  String _time(ReminderRule r) =>
      TimeOfDay(hour: r.hour, minute: r.minute).format(context);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reminder schedule')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 30),
        children: [
          _card(
            'Daily reminders',
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Remind me to drink'),
              subtitle: Text(
                _enabled
                    ? 'Droplet will use your schedule'
                    : 'Reminders are paused',
                style: const TextStyle(color: Colors.white54),
              ),
              value: _enabled,
              onChanged: (v) async {
                setState(() => _enabled = v);
                await _persist();
              },
            ),
          ),
          const SizedBox(height: 14),
          _card(
            'Schedule',
            Column(
              children: [
                if (_rules.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'No reminders yet.',
                      style: TextStyle(color: Colors.white54),
                    ),
                  ),
                ...List.generate(
                  _rules.length,
                  (i) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(
                      Icons.alarm_rounded,
                      color: Color(0xFF49C8FF),
                    ),
                    title: Text(
                      _time(_rules[i]),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    subtitle: Text(
                      _rules[i].weekdays.isEmpty
                          ? 'Every day'
                          : _rules[i].weekdays.map(_dayName).join(', '),
                      style: const TextStyle(color: Colors.white54),
                    ),
                    onTap: () => _editTime(i),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: _rules[i].enabled,
                          onChanged: (v) async {
                            setState(
                              () => _rules[i] = _rules[i].copyWith(enabled: v),
                            );
                            await _persist();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded),
                          onPressed: () async {
                            setState(() => _rules.removeAt(i));
                            await _persist();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _addRule,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add reminder'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _card(
            'Smart reminders',
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Adaptive hydration'),
              subtitle: const Text(
                'Premium: gently nudge me when I fall behind my normal pace.',
                style: TextStyle(color: Colors.white54),
              ),
              value: _smart,
              onChanged: (v) async {
                setState(() => _smart = v);
                await _persist();
              },
            ),
          ),
          const SizedBox(height: 14),
          _card(
            'Reminder sound',
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Play notification sound'),
              value: _sound,
              onChanged: (v) async {
                setState(() => _sound = v);
                await _persist();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(String title, Widget child) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: const Color(0xFF102A4A),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: Colors.white10),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
  String _dayName(int d) =>
      const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][d - 1];
}
