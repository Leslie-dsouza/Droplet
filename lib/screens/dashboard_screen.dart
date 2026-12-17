import 'package:flutter/material.dart';

import '../models/hydration_data.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';
import '../widgets/hydration_card.dart';
import '../widgets/gamification_card.dart';
import '../widgets/progress_card.dart';
import '../widgets/reward_celebration.dart';
import '../widgets/water_progress.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.initialData,
    required this.storage,
    required this.onDataChanged,
  });

  final HydrationData initialData;
  final StorageService storage;
  final ValueChanged<HydrationData> onDataChanged;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late HydrationData _data;
  int _tab = 0;
  bool _showReward = false;

  @override
  void initState() {
    super.initState();
    _data = widget.initialData;
  }

  Future<void> _save(
    HydrationData data, {
    bool schedule = true,
  }) async {
    if (!mounted) return;

    setState(() {
      _data = data;
    });

    widget.onDataChanged(data);
    await widget.storage.save(data);

    if (schedule) {
      await NotificationService.instance.reschedule(data);
    }
  }

  Future<void> _addWater([int? amount]) async {
    final key = _data.todayKey;
    final history = Map<String, int>.from(_data.history);
    final previousIntake = _data.todayIntake;
    final amountMl = amount ?? _data.glassSize;
    final newIntake = previousIntake + amountMl;

    history[key] = newIntake;

    final logs = List<DrinkLog>.from(_data.logs);
    logs.add(
      DrinkLog(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        amountMl: amountMl,
        timestamp: DateTime.now(),
      ),
    );

    final reachedGoal =
        previousIntake < _data.dailyGoal &&
        newIntake >= _data.dailyGoal;

    await _save(
      _data.copyWith(
        history: history,
        logs: logs,
      ),
    );

    if (!mounted) return;

    if (reachedGoal) {
      setState(() {
        _showReward = true;
      });
    }
  }

  Future<void> _removeWater() async {
    final key = _data.todayKey;
    final history = Map<String, int>.from(_data.history);
    final current = history[key] ?? 0;
    final logs = List<DrinkLog>.from(_data.logs);
    final now = DateTime.now();

    final index = logs.lastIndexWhere((log) {
      final local = log.timestamp.toLocal();
      return local.year == now.year &&
          local.month == now.month &&
          local.day == now.day;
    });

    // Remove the latest drink's actual amount, including custom cup sizes.
    final amountToRemove =
        index >= 0 ? logs[index].amountMl : _data.glassSize;
    final newAmount = (current - amountToRemove).clamp(0, current).toInt();
    history[key] = newAmount;

    if (index >= 0) {
      logs.removeAt(index);
    }

    await _save(
      _data.copyWith(
        history: history,
        logs: logs,
      ),
    );
  }

  Future<void> _saveSettings(HydrationData data) async {
    await _save(data);
  }

  Future<void> _resetApp() async {
    final navigator = Navigator.of(context);

    await widget.storage.clear();

    if (!mounted) return;

    navigator.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const _RestartMessage(),
      ),
      (route) => false,
    );
  }

  Future<void> _refreshData() async {
    final latest = await widget.storage.load();

    if (!mounted) return;

    setState(() {
      _data = latest;
    });

    widget.onDataChanged(latest);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      _home(),
      StatisticsScreen(data: _data),
      SettingsScreen(
        data: _data,
        onSave: _saveSettings,
        onReset: _resetApp,
      ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          pages[_tab],
          if (_tab == 0)
            Positioned.fill(
              child: RewardCelebration(
                visible: _showReward,
                onFinished: () {
                  if (!mounted) return;

                  setState(() {
                    _showReward = false;
                  });
                },
              ),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) {
          setState(() {
            _tab = value;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.water_drop_outlined),
            selectedIcon: Icon(Icons.water_drop_rounded),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart_rounded),
            label: 'Stats',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  List<int> get _quickCupSizes {
    final available = _data.customCups.toSet().toList();
    if (available.isEmpty) {
      return [_data.glassSize];
    }

    final ordered = <int>[
      if (available.contains(_data.glassSize)) _data.glassSize,
      ...available.where((size) => size != _data.glassSize),
    ];

    return ordered.take(5).toList();
  }

  Widget _home() {
    final progress = _data.todayProgress;
    final percent = (progress * 100).round();
    final goalReached = _data.todayIntake >= _data.dailyGoal;

    final message = goalReached
        ? 'Daily goal crushed! 🎉'
        : percent >= 80
            ? 'Almost there — keep it up! 🔥'
            : percent >= 50
                ? 'Great progress — keep going! 💪'
                : 'Every sip counts — keep going! 💧';

    final cups = _quickCupSizes;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _refreshData,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
          children: [
            Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good day 👋',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Stay hydrated',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF49C8FF)
                        .withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.water_drop_rounded,
                    color: Color(0xFF49C8FF),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Center(
              child: WaterProgress(
                progress: progress,
                intake: _data.todayIntake,
                goal: _data.dailyGoal,
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: Text(
                  message,
                  key: ValueKey(message),
                  style: TextStyle(
                    color: goalReached
                        ? const Color(0xFF72E081)
                        : const Color(0xFF8DB5DA),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _ActionButton(
                    icon: Icons.remove_rounded,
                    label: 'Remove',
                    onTap: _removeWater,
                    secondary: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: _ActionButton(
                    icon: goalReached
                        ? Icons.celebration_rounded
                        : Icons.water_drop_rounded,
                    label: goalReached
                        ? 'Goal Reached!  Log More'
                        : 'I Drank Water  (+${_data.glassSize}ml)',
                    onTap: () => _addWater(),
                    success: goalReached,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _QuickCupRow(
              cups: cups,
              onAdd: _addWater,
            ),
            const SizedBox(height: 18),
            ProgressCard(
              intake: _data.todayIntake,
              goal: _data.dailyGoal,
              remaining: _data.remaining,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: HydrationCard(
                    title: 'Goal',
                    value: '${_data.dailyGoal} ml',
                    subtitle: 'daily target',
                    icon: Icons.flag_rounded,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: HydrationCard(
                    title: 'Streak',
                    value: '${_data.currentStreak} days',
                    subtitle: 'completed',
                    icon: Icons.local_fire_department_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            GamificationCard(
              history: _data.history,
              dailyGoal: _data.dailyGoal,
              currentStreak: _data.currentStreak,
            ),
            const SizedBox(height: 14),
            _TodayLogPreview(
              logs: _data.todayLogs,
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickCupRow extends StatelessWidget {
  const _QuickCupRow({
    required this.cups,
    required this.onAdd,
  });

  final List<int> cups;
  final Future<void> Function(int amount) onAdd;

  @override
  Widget build(BuildContext context) {
    if (cups.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: cups.length,
        separatorBuilder: (_, index) =>
            const SizedBox(width: 8),
        itemBuilder: (_, index) {
          final cup = cups[index];

          return OutlinedButton(
            onPressed: () => onAdd(cup),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(
                horizontal: 13,
              ),
              side: const BorderSide(
                color: Colors.white10,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: Text('+${cup}ml'),
          );
        },
      ),
    );
  }
}

class _TodayLogPreview extends StatelessWidget {
  const _TodayLogPreview({
    required this.logs,
  });

  final List<DrinkLog> logs;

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
          const Text(
            'Today\'s drinks',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          if (logs.isEmpty)
            const Text(
              'No drinks logged yet.',
              style: TextStyle(
                color: Colors.white54,
              ),
            )
          else
            ...logs.reversed.take(4).map(
              (log) {
                final local = log.timestamp.toLocal();

                final time =
                    '${local.hour.toString().padLeft(2, '0')}:'
                    '${local.minute.toString().padLeft(2, '0')}';

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 5,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.water_drop_rounded,
                        color: Color(0xFF49C8FF),
                        size: 18,
                      ),
                      const SizedBox(width: 9),
                      Text(
                        '${log.amountMl} ml',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        time,
                        style: const TextStyle(
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.secondary = false,
    this.success = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool secondary;
  final bool success;

  @override
  State<_ActionButton> createState() =>
      _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) {
        setState(() {
          _pressed = true;
        });
      },
      onTapCancel: () {
        setState(() {
          _pressed = false;
        });
      },
      onTapUp: (_) {
        setState(() {
          _pressed = false;
        });

        widget.onTap();
      },
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1,
        duration: const Duration(milliseconds: 100),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          height: 58,
          decoration: BoxDecoration(
            gradient: widget.success
                ? const LinearGradient(
                    colors: [
                      Color(0xFF35C84B),
                      Color(0xFF74DF68),
                    ],
                  )
                : widget.secondary
                    ? null
                    : const LinearGradient(
                        colors: [
                          Color(0xFF49C8FF),
                          Color(0xFF238BFF),
                        ],
                      ),
            color: widget.success
                ? null
                : widget.secondary
                    ? const Color(0xFF102A4A)
                    : null,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
              color: widget.secondary
                  ? Colors.white10
                  : Colors.transparent,
            ),
            boxShadow: widget.success
                ? [
                    BoxShadow(
                      color: const Color(0xFF4ED45C)
                          .withValues(alpha: 0.28),
                      blurRadius: 20,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisAlignment:
                MainAxisAlignment.center,
            children: [
              Icon(
                widget.icon,
                color: widget.secondary
                    ? const Color(0xFF49C8FF)
                    : Colors.white,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: Text(
                  widget.label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RestartMessage extends StatelessWidget {
  const _RestartMessage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF49C8FF),
                size: 64,
              ),
              SizedBox(height: 18),
              Text(
                'Droplet data was reset.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Restart the app to begin again.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
