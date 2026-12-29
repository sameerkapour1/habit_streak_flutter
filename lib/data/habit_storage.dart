import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';

class HabitStorage {
  HabitStorage({Future<SharedPreferences>? prefsFuture})
      : _prefsFuture = prefsFuture ?? SharedPreferences.getInstance();

  static const String storageKey = 'habit_streak.habits.v1';
  static const String moodsKey = 'habit_streak.moods.v1';
  static const String settingsKey = 'habit_streak.settings.v1';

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

  Future<Map<String, DailyMood>> loadMoods() async {
    final prefs = await _prefsFuture;
    final raw = prefs.getString(moodsKey);
    if (raw == null) return <String, DailyMood>{};

    final decoded = jsonDecode(raw);
    if (decoded is! Map) return <String, DailyMood>{};

    final moods = <String, DailyMood>{};
    for (final entry in decoded.entries) {
      if (entry.key is String && entry.value is String) {
        final mood = DailyMood.fromName(entry.value as String);
        if (mood != null) moods[entry.key as String] = mood;
      }
    }
    return moods;
  }

  Future<void> saveMoods(Map<String, DailyMood> moods) async {
    final prefs = await _prefsFuture;
    final raw = {for (final entry in moods.entries) entry.key: entry.value.name};
    await prefs.setString(moodsKey, jsonEncode(raw));
  }

  Future<AppSettings> loadSettings() async {
    final prefs = await _prefsFuture;
    final raw = prefs.getString(settingsKey);
    if (raw == null) return const AppSettings();

    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return const AppSettings();
    return AppSettings.fromJson(decoded);
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await _prefsFuture;
    await prefs.setString(settingsKey, jsonEncode(settings.toJson()));
  }

  String exportBackupJson({
    required List<Habit> habits,
    required Map<String, DailyMood> moods,
    required AppSettings settings,
  }) {
    final payload = {
      'schemaVersion': 2,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
      'moods': {for (final entry in moods.entries) entry.key: entry.value.name},
      'habits': habits.map((h) => h.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}
