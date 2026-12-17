import 'package:flutter/material.dart';

import '../models/hydration_data.dart';
import 'cup_sizes_screen.dart';
import 'quiet_hours_screen.dart';
import 'reminder_schedule_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.data,
    required this.onSave,
    required this.onReset,
  });

  final HydrationData data;
  final Future<void> Function(HydrationData data) onSave;
  final Future<void> Function() onReset;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late double _goal;
  late int _glass;
  late bool _reminders;
  late String _unit;
  late String _language;
  late bool _sound;
  late bool _smart;

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant SettingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.data != widget.data) {
      _sync();
    }
  }

  void _sync() {
    _goal = widget.data.dailyGoal.toDouble();
    _glass = widget.data.glassSize;
    _reminders = widget.data.remindersEnabled;
    _unit = widget.data.unit;
    _language = widget.data.language;
    _sound = widget.data.reminderSound;
    _smart = widget.data.smartReminders;
  }

  Future<void> _save() async {
    await widget.onSave(
      widget.data.copyWith(
        dailyGoal: _goal.round(),
        glassSize: _glass,
        remindersEnabled: _reminders,
        unit: _unit,
        language: _language,
        reminderSound: _sound,
        smartReminders: _smart,
      ),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings saved'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _open(Widget page) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => page,
      ),
    );

    if (mounted) {
      setState(_sync);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
        children: [
          const Text(
            'Settings',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 22),

          // DAILY GOAL
          _Section(
            title: 'Daily goal',
            child: Column(
              children: [
                Text(
                  '${_goal.round()} ml',
                  style: const TextStyle(
                    color: Color(0xFF49C8FF),
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Slider(
                  min: 1000,
                  max: 4000,
                  divisions: 30,
                  value: _goal,
                  onChanged: (value) {
                    setState(() {
                      _goal = value;
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // GLASS SIZE
          _Section(
            title: 'Glass size',
            child: Wrap(
              spacing: 9,
              runSpacing: 9,
              children: widget.data.customCups.map((size) {
                return ChoiceChip(
                  label: Text('$size ml'),
                  selected: _glass == size,
                  onSelected: (_) {
                    setState(() {
                      _glass = size;
                    });
                  },
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 14),

          // REMINDERS
          _Section(
            title: 'Reminders',
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Hydration reminders'),
                  subtitle: Text(
                    _reminders
                        ? 'Active schedule'
                        : 'Reminders are off',
                    style: const TextStyle(
                      color: Colors.white54,
                    ),
                  ),
                  value: _reminders,
                  onChanged: (value) {
                    setState(() {
                      _reminders = value;
                    });
                  },
                ),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.schedule_rounded,
                    color: Color(0xFF49C8FF),
                  ),
                  title: const Text('Reminder schedule'),
                  subtitle: Text(
                    '${widget.data.reminders.where((r) => r.enabled).length} active reminders',
                    style: const TextStyle(
                      color: Colors.white54,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                  ),
                  onTap: () {
                    _open(
                      ReminderScheduleScreen(
                        data: widget.data.copyWith(
                          remindersEnabled: _reminders,
                          reminderSound: _sound,
                          smartReminders: _smart,
                        ),
                        onSave: widget.onSave,
                      ),
                    );
                  },
                ),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.nights_stay_rounded,
                    color: Color(0xFF49C8FF),
                  ),
                  title: const Text('Quiet hours'),
                  subtitle: Text(
                    '${_formatMinutes(widget.data.quietStartMinutes)} – ${_formatMinutes(widget.data.quietEndMinutes)}',
                    style: const TextStyle(
                      color: Colors.white54,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                  ),
                  onTap: () {
                    _open(
                      QuietHoursScreen(
                        data: widget.data,
                        onSave: widget.onSave,
                      ),
                    );
                  },
                ),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Adaptive / smart reminders',
                  ),
                  subtitle: const Text(
                    'Premium pace-aware nudges',
                    style: TextStyle(
                      color: Colors.white54,
                    ),
                  ),
                  value: _smart,
                  onChanged: (value) {
                    setState(() {
                      _smart = value;
                    });
                  },
                ),

                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Reminder sound'),
                  value: _sound,
                  onChanged: (value) {
                    setState(() {
                      _sound = value;
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // PERSONALIZATION
          _Section(
            title: 'Personalization',
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.local_drink_rounded,
                    color: Color(0xFF49C8FF),
                  ),
                  title: const Text('Cup & Bottle Sizes'),
                  subtitle: const Text(
                    'Choose and add your own cups or bottles',
                    style: TextStyle(
                      color: Colors.white54,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                  ),
                  onTap: () {
                    _open(
                      CupSizesScreen(
                        data: widget.data,
                        onSave: widget.onSave,
                      ),
                    );
                  },
                ),

                const SizedBox(height: 8),

                // UNIT
                DropdownButtonFormField<String>(
                  initialValue: _unit,
                  decoration: const InputDecoration(
                    labelText: 'Unit',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'ml',
                      child: Text('Milliliters (ml)'),
                    ),
                    DropdownMenuItem(
                      value: 'L',
                      child: Text('Liters (L)'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _unit = value;
                      });
                    }
                  },
                ),

                const SizedBox(height: 12),

                // LANGUAGE
                DropdownButtonFormField<String>(
                  initialValue: _language,
                  decoration: const InputDecoration(
                    labelText: 'Language',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'English',
                      child: Text('English'),
                    ),
                    DropdownMenuItem(
                      value: 'Kannada',
                      child: Text('Kannada'),
                    ),
                    DropdownMenuItem(
                      value: 'Hindi',
                      child: Text('Hindi'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() {
                        _language = value;
                      });
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // SAVE
          SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: _save,
              icon: const Icon(
                Icons.save_rounded,
              ),
              label: const Text(
                'Save settings',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),

          const SizedBox(height: 30),

          // RESET
          OutlinedButton.icon(
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    title: const Text('Reset Droplet?'),
                    content: const Text(
                      'This removes your saved goals, reminders '
                      'and hydration history.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context, false);
                        },
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () {
                          Navigator.pop(context, true);
                        },
                        child: const Text('Reset'),
                      ),
                    ],
                  );
                },
              );

              if (confirmed == true) {
                await widget.onReset();
              }
            },
            icon: const Icon(
              Icons.restart_alt_rounded,
            ),
            label: const Text('Reset app data'),
          ),
        ],
      ),
    );
  }

  String _formatMinutes(int minutes) {
    return TimeOfDay(
      hour: (minutes ~/ 60) % 24,
      minute: minutes % 60,
    ).format(context);
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF102A4A),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white10,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}