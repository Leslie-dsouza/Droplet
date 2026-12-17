import 'package:flutter/material.dart';

import '../models/hydration_data.dart';

class QuietHoursScreen extends StatefulWidget {
  const QuietHoursScreen({
    super.key,
    required this.data,
    required this.onSave,
  });

  final HydrationData data;
  final Future<void> Function(HydrationData data) onSave;

  @override
  State<QuietHoursScreen> createState() => _QuietHoursScreenState();
}

class _QuietHoursScreenState extends State<QuietHoursScreen> {
  late TimeOfDay _start;
  late TimeOfDay _end;

  @override
  void initState() {
    super.initState();

    _start = _fromMinutes(widget.data.quietStartMinutes);
    _end = _fromMinutes(widget.data.quietEndMinutes);
  }

  TimeOfDay _fromMinutes(int minutes) {
    return TimeOfDay(
      hour: (minutes ~/ 60) % 24,
      minute: minutes % 60,
    );
  }

  Future<void> _pick(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _start : _end,
    );

    if (picked == null) {
      return;
    }

    setState(() {
      if (isStart) {
        _start = picked;
      } else {
        _end = picked;
      }
    });

    await widget.onSave(
      widget.data.copyWith(
        quietStartMinutes: _start.hour * 60 + _start.minute,
        quietEndMinutes: _end.hour * 60 + _end.minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiet hours'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF102A4A),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.nights_stay_rounded,
                  color: Color(0xFF49C8FF),
                  size: 48,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Mute reminders while you sleep',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 18),

                ListTile(
                  title: const Text('From'),
                  trailing: Text(
                    _start.format(context),
                    style: const TextStyle(
                      color: Color(0xFF49C8FF),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onTap: () => _pick(true),
                ),

                ListTile(
                  title: const Text('Until'),
                  trailing: Text(
                    _end.format(context),
                    style: const TextStyle(
                      color: Color(0xFF49C8FF),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onTap: () => _pick(false),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Reminders inside this period are skipped when '
                  'Droplet schedules notifications.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white54,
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