import 'package:flutter/material.dart';

import 'models/hydration_data.dart';
import 'screens/dashboard_screen.dart';
import 'screens/goal_setup_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/reminder_setup_screen.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DropletApp());
}

class DropletApp extends StatelessWidget {
  const DropletApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Droplet',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const AppEntry(),
    );
  }
}

class AppEntry extends StatefulWidget {
  const AppEntry({super.key});

  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  final StorageService _storage = StorageService();
  HydrationData? _data;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    NotificationService.instance.initialize();
    _load();
  }

  Future<void> _load() async {
    final data = await _storage.load();
    if (!mounted) return;
    setState(() {
      _data = data;
      _loading = false;
    });
  }

  Future<void> _finishSetup({
    required int goal,
    required int glassSize,
    required bool reminders,
  }) async {
    final current = _data ?? HydrationData.defaults();
    final updated = current.copyWith(
      dailyGoal: goal,
      glassSize: glassSize,
      remindersEnabled: reminders,
      setupComplete: true,
    );
    await _storage.save(updated);
    await NotificationService.instance.reschedule(updated);
    if (!mounted) return;
    setState(() => _data = updated);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final data = _data ?? HydrationData.defaults();

    if (!data.setupComplete) {
      return OnboardingScreen(
        onFinished: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => GoalSetupScreen(
                initialGoal: data.dailyGoal,
                initialGlassSize: data.glassSize,
                onContinue: (goal, glassSize) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ReminderSetupScreen(
                        initialEnabled: data.remindersEnabled,
                        onFinish: (enabled) async {
                          await _finishSetup(
                            goal: goal,
                            glassSize: glassSize,
                            reminders: enabled,
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      );
    }

    return DashboardScreen(
      initialData: data,
      storage: _storage,
      onDataChanged: (updated) {
        setState(() => _data = updated);
      },
    );
  }
}
