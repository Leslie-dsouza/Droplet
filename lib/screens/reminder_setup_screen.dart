import 'package:flutter/material.dart';

import '../widgets/next_button.dart';

class ReminderSetupScreen extends StatefulWidget {
  const ReminderSetupScreen({
    super.key,
    required this.initialEnabled,
    required this.onFinish,
  });

  final bool initialEnabled;
  final Future<void> Function(bool enabled) onFinish;

  @override
  State<ReminderSetupScreen> createState() => _ReminderSetupScreenState();
}

class _ReminderSetupScreenState extends State<ReminderSetupScreen> {
  late bool _enabled;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _enabled = widget.initialEnabled;
  }

  Future<void> _finish() async {
    setState(() => _saving = true);
    await widget.onFinish(_enabled);
    if (!mounted) return;
    setState(() => _saving = false);
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stay on track')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Spacer(),
            const Icon(
              Icons.notifications_active_rounded,
              size: 90,
              color: Color(0xFF49C8FF),
            ),
            const SizedBox(height: 25),
            const Text(
              'Gentle reminders',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            const Text(
              'Turn reminders on so Droplet can help you remember to drink water during your active hours.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white54,
                fontSize: 16,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 30),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              title: const Text(
                'Enable reminders',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                _enabled ? 'Reminders are enabled' : 'Reminders are off',
                style: const TextStyle(color: Colors.white54),
              ),
              value: _enabled,
              onChanged: (value) => setState(() => _enabled = value),
            ),
            const Spacer(),
            AnimatedButton(
              text: _saving ? 'Saving...' : 'Start Hydrating',
              icon: Icons.water_drop_rounded,
              onPressed: _saving ? () {} : _finish,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
