import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/hydration_data.dart';

class StorageService {
  static const _key = 'droplet_hydration_data';

  Future<HydrationData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);

    if (raw == null || raw.isEmpty) {
      return HydrationData.defaults();
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return HydrationData.fromJson(decoded);
      }
    } catch (_) {
      // Fall back to defaults if saved data is damaged.
    }

    return HydrationData.defaults();
  }

  Future<void> save(HydrationData data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(data.toJson()));
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
