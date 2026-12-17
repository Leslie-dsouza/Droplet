import 'package:flutter/material.dart';

import '../models/hydration_data.dart';

class CupSizesScreen extends StatefulWidget {
  const CupSizesScreen({
    super.key,
    required this.data,
    required this.onSave,
  });

  final HydrationData data;
  final ValueChanged<HydrationData> onSave;

  @override
  State<CupSizesScreen> createState() => _CupSizesScreenState();
}

class _CupSizesScreenState extends State<CupSizesScreen> {
  late List<int> _cups;
  late int _defaultCup;

  static const List<int> _presets = [
    100, 150, 200, 250, 300, 400, 500, 600, 750, 1000
  ];

  @override
  void initState() {
    super.initState();

    _cups = List<int>.from(widget.data.customCups);

    if (_cups.isEmpty) {
      _cups = [250, 500, 750, 1000];
    }

    _defaultCup = _cups.contains(widget.data.glassSize)
        ? widget.data.glassSize
        : _cups.first;
  }

  void _save() {
    final cups = _cups.where((e) => e > 0).toSet().toList()..sort();

    if (cups.isEmpty) {
      cups.add(250);
    }

    final selected = cups.contains(_defaultCup) ? _defaultCup : cups.first;

    widget.onSave(
      widget.data.copyWith(
        customCups: cups,
        glassSize: selected,
      ),
    );
  }

  Future<void> _addCustom() async {
    final value = await _showSizeDialog();

    if (value == null) return;

    if (_cups.contains(value)) {
      _selectDefault(value);
      return;
    }

    setState(() {
      _cups.add(value);
      _cups.sort();
      _defaultCup = value;
    });

    _save();
  }

  Future<void> _edit(int oldValue) async {
    final value = await _showSizeDialog(initialValue: oldValue);

    if (value == null) return;

    if (value != oldValue && _cups.contains(value)) {
      _selectDefault(value);
      return;
    }

    setState(() {
      final index = _cups.indexOf(oldValue);

      if (index != -1) {
        _cups[index] = value;
      }

      _cups = _cups.toSet().toList()..sort();

      if (_defaultCup == oldValue) {
        _defaultCup = value;
      }
    });

    _save();
  }

  Future<void> _delete(int value) async {
    if (_cups.length == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Keep at least one cup size.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove cup size?'),
        content: Text('$value ml will be removed from your quick-add list.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _cups.remove(value);

      if (_defaultCup == value) {
        _defaultCup = _cups.first;
      }
    });

    _save();
  }

  void _selectDefault(int value) {
    setState(() {
      _defaultCup = value;
    });

    _save();
  }

  Future<int?> _showSizeDialog({int? initialValue}) {
    return showDialog<int>(
      context: context,
      builder: (_) => _CupSizeDialog(initialValue: initialValue),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Cup & Bottle Sizes',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            onPressed: _addCustom,
            icon: const Icon(Icons.add_rounded),
            tooltip: 'Add cup',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF102A4A),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: Colors.white10),
              ),
              child: const Row(
                children: [
                  _WaterIcon(),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quick hydration',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Choose the sizes you normally drink from. '
                          'Your default size is used for quick logging.',
                          style: TextStyle(
                            color: Colors.white54,
                            height: 1.4,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Your sizes',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Tap a size to make it your default.',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            ..._cups.map(_buildCupTile),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _addCustom,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add custom size'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(17),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Quick presets',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _presets.map((size) {
                final exists = _cups.contains(size);

                return ActionChip(
                  avatar: Icon(
                    exists ? Icons.check_rounded : Icons.add_rounded,
                    size: 17,
                  ),
                  label: Text('$size ml'),
                  onPressed: () {
                    if (exists) {
                      _selectDefault(size);
                    } else {
                      setState(() {
                        _cups.add(size);
                        _cups.sort();
                        _defaultCup = size;
                      });
                      _save();
                    }
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF49C8FF).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: const Color(0xFF49C8FF).withValues(alpha: 0.15),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: Color(0xFF49C8FF),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Default cup: $_defaultCup ml',
                      style: const TextStyle(
                        color: Color(0xFF9BD5FF),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCupTile(int value) {
    final selected = value == _defaultCup;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF49C8FF).withValues(alpha: 0.10)
              : const Color(0xFF102A4A),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? const Color(0xFF49C8FF).withValues(alpha: 0.45)
                : Colors.white10,
          ),
        ),
        child: ListTile(
          onTap: () => _selectDefault(value),
          leading: CircleAvatar(
            backgroundColor:
                const Color(0xFF49C8FF).withValues(alpha: 0.12),
            child: const Icon(
              Icons.local_drink_rounded,
              color: Color(0xFF49C8FF),
            ),
          ),
          title: Text(
            '$value ml',
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(
            selected ? 'Default cup' : 'Tap to make default',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
          trailing: PopupMenuButton<String>(
            onSelected: (action) {
              if (action == 'edit') {
                _edit(value);
              } else if (action == 'delete') {
                _delete(value);
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'edit',
                child: Text('Edit'),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Text('Delete'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CupSizeDialog extends StatefulWidget {
  const _CupSizeDialog({this.initialValue});

  final int? initialValue;

  @override
  State<_CupSizeDialog> createState() => _CupSizeDialogState();
}

class _CupSizeDialogState extends State<_CupSizeDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.initialValue?.toString() ?? '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = int.tryParse(_controller.text.trim());

    if (value == null || value < 50 || value > 5000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a size between 50 ml and 5000 ml.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.initialValue == null ? 'Add cup size' : 'Edit cup size',
      ),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          labelText: 'Amount',
          suffixText: 'ml',
          hintText: 'e.g. 750',
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

class _WaterIcon extends StatelessWidget {
  const _WaterIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: const Color(0xFF49C8FF).withValues(alpha: 0.12),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.water_drop_rounded,
        color: Color(0xFF49C8FF),
      ),
    );
  }
}
