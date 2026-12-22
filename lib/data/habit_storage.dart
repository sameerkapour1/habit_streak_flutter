import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';

class HabitStorage {
  HabitStorage({Future<SharedPreferences>? prefsFuture})
      : _prefsFuture = prefsFuture ?? SharedPreferences.getInstance();

  static const String storageKey = 'habit_streak.habits.v1';

  final Future<SharedPreferences> _prefsFuture;

  /// Returns `null` when no habits have ever been saved yet (first launch),
  /// or a (possibly empty) list once the user has saved state.
  Future<List<Habit>?> loadHabits() async {
    final prefs = await _prefsFuture;
    final raw = prefs.getString(storageKey);
    if (raw == null) return null;

    final decoded = jsonDecode(raw);
    if (decoded is! List) return <Habit>[];

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Habit.fromJson)
        .toList();
  }

  Future<void> saveHabits(List<Habit> habits) async {
    final prefs = await _prefsFuture;
    final encoded = jsonEncode(habits.map((h) => h.toJson()).toList());
    await prefs.setString(storageKey, encoded);
  }
}
