import 'package:material_ui/material_ui.dart';

/// Returns a local calendar date key in `YYYY-MM-DD` format.
String formatDateKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Parses a `YYYY-MM-DD` key into a local midnight [DateTime], or null if invalid.
DateTime? parseDateKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) return null;
  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  final day = int.tryParse(parts[2]);
  if (year == null || month == null || day == null) return null;
  return DateTime(year, month, day);
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

enum TimeOfDayBucket {
  morning('Morning', Icons.wb_sunny_rounded),
  afternoon('Afternoon', Icons.wb_cloudy_rounded),
  evening('Evening', Icons.nights_stay_rounded),
  anytime('Anytime', Icons.all_inclusive_rounded);

  const TimeOfDayBucket(this.label, this.icon);

  final String label;
  final IconData icon;

  static TimeOfDayBucket fromName(String? value) {
    for (final bucket in values) {
      if (bucket.name == value) return bucket;
    }
    return TimeOfDayBucket.anytime;
  }
}

enum DailyMood {
  energized('Energized', Icons.bolt_rounded),
  steady('Steady', Icons.spa_rounded),
  grateful('Grateful', Icons.favorite_rounded),
  tired('Low energy', Icons.bedtime_rounded);

  const DailyMood(this.label, this.icon);

  final String label;
  final IconData icon;

  static DailyMood? fromName(String? value) {
    if (value == null) return null;
    for (final mood in values) {
      if (mood.name == value) return mood;
    }
    return null;
  }
}

class HabitTemplate {
  const HabitTemplate({
    required this.title,
    required this.cue,
    required this.bucket,
    required this.colorIndex,
    required this.shapeIndex,
    required this.iconIndex,
    required this.targetPerDay,
  });

  final String title;
  final String cue;
  final TimeOfDayBucket bucket;
  final int colorIndex;
  final int shapeIndex;
  final int iconIndex;
  final int targetPerDay;

  static const List<HabitTemplate> presets = [
    HabitTemplate(
      title: 'Hydrate well',
      cue: 'One glass every 2 hours',
      bucket: TimeOfDayBucket.morning,
      colorIndex: 0,
      shapeIndex: 0,
      iconIndex: 0,
      targetPerDay: 6,
    ),
    HabitTemplate(
      title: 'Sunlight walk',
      cue: 'Right after breakfast',
      bucket: TimeOfDayBucket.morning,
      colorIndex: 1,
      shapeIndex: 1,
      iconIndex: 1,
      targetPerDay: 1,
    ),
    HabitTemplate(
      title: 'Deep focus block',
      cue: 'Phone face down, 25 min',
      bucket: TimeOfDayBucket.afternoon,
      colorIndex: 2,
      shapeIndex: 3,
      iconIndex: 2,
      targetPerDay: 2,
    ),
    HabitTemplate(
      title: 'Evening reading',
      cue: '10 pages before sleep',
      bucket: TimeOfDayBucket.evening,
      colorIndex: 3,
      shapeIndex: 2,
      iconIndex: 3,
      targetPerDay: 1,
    ),
    HabitTemplate(
      title: 'Strength session',
      cue: 'Full body mobility + reps',
      bucket: TimeOfDayBucket.afternoon,
      colorIndex: 4,
      shapeIndex: 4,
      iconIndex: 4,
      targetPerDay: 1,
    ),
    HabitTemplate(
      title: 'Box breathing',
      cue: '5 calm minutes to reset',
      bucket: TimeOfDayBucket.evening,
      colorIndex: 5,
      shapeIndex: 5,
      iconIndex: 5,
      targetPerDay: 1,
    ),
  ];
}

@immutable
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.useDynamicColor = true,
    this.highContrast = false,
    this.paletteIndex = 0,
    this.moveCompletedToBottom = false,
    this.hapticsEnabled = true,
    this.weekStartsMonday = true,
  });

  final ThemeMode themeMode;
  final bool useDynamicColor;
  final bool highContrast;
  final int paletteIndex;
  final bool moveCompletedToBottom;
  final bool hapticsEnabled;
  final bool weekStartsMonday;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? useDynamicColor,
    bool? highContrast,
    int? paletteIndex,
    bool? moveCompletedToBottom,
    bool? hapticsEnabled,
    bool? weekStartsMonday,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      useDynamicColor: useDynamicColor ?? this.useDynamicColor,
      highContrast: highContrast ?? this.highContrast,
      paletteIndex: paletteIndex ?? this.paletteIndex,
      moveCompletedToBottom:
          moveCompletedToBottom ?? this.moveCompletedToBottom,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      weekStartsMonday: weekStartsMonday ?? this.weekStartsMonday,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'themeMode': themeMode.name,
      'useDynamicColor': useDynamicColor,
      'highContrast': highContrast,
      'paletteIndex': paletteIndex,
      'moveCompletedToBottom': moveCompletedToBottom,
      'hapticsEnabled': hapticsEnabled,
      'weekStartsMonday': weekStartsMonday,
    };
  }

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final modeName = json['themeMode'] as String?;
    final mode = ThemeMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => ThemeMode.system,
    );
    return AppSettings(
      themeMode: mode,
      useDynamicColor: json['useDynamicColor'] as bool? ?? true,
      highContrast: json['highContrast'] as bool? ?? false,
      paletteIndex: json['paletteIndex'] as int? ?? 0,
      moveCompletedToBottom: json['moveCompletedToBottom'] as bool? ?? false,
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      weekStartsMonday: json['weekStartsMonday'] as bool? ?? true,
    );
  }
}

@immutable
class HabitMilestone {
  const HabitMilestone({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.shapeIndex,
    required this.colorIndex,
    required this.iconIndex,
    required this.unlocked,
    required this.progress,
  });

  final String id;
  final String title;
  final String subtitle;
  final int shapeIndex;
  final int colorIndex;
  final int iconIndex;
  final bool unlocked;
  final double progress;
}

@immutable
class Habit {
  Habit({
    required this.id,
    required this.title,
    required this.colorIndex,
    required this.iconIndex,
    required this.createdAt,
    this.cue = '',
    this.bucket = TimeOfDayBucket.anytime,
    this.shapeIndex = 0,
    this.targetPerDay = 1,
    Set<int>? scheduledDays,
    Map<String, int>? completions,
    Set<String>? completedDates,
    Set<String>? freezeDates,
  })  : scheduledDays = Set.unmodifiable(
          scheduledDays ?? const {1, 2, 3, 4, 5, 6, 7},
        ),
        completions = Map.unmodifiable(
          completions ??
              {
                for (final key in completedDates ?? const <String>{})
                  key: targetPerDay,
              },
        ),
        freezeDates = Set.unmodifiable(freezeDates ?? const <String>{});

  final String id;
  final String title;
  final String cue;
  final TimeOfDayBucket bucket;
  final int colorIndex;
  final int shapeIndex;
  final int iconIndex;
  final int targetPerDay;
  final Set<int> scheduledDays;
  final Map<String, int> completions;
  final Set<String> freezeDates;
  final DateTime createdAt;

  /// Legacy compatibility set of dates where the daily goal was fully reached.
  Set<String> get completedDates {
    final result = <String>{};
    for (final entry in completions.entries) {
      if (entry.value >= targetPerDay) {
        result.add(entry.key);
      }
    }
    return result;
  }

  bool get isCountable => targetPerDay > 1;

  bool isScheduledOn(DateTime date) => scheduledDays.contains(date.weekday);

  int countOn(DateTime date) => completions[formatDateKey(date)] ?? 0;

  bool isFrozenOn(DateTime date) => freezeDates.contains(formatDateKey(date));

  double progressOn(DateTime date) {
    if (targetPerDay <= 0) return 0;
    return (countOn(date) / targetPerDay).clamp(0.0, 1.0);
  }

  bool isCompletedOn(DateTime date) => countOn(date) >= targetPerDay;

  int get totalCheckIns {
    var total = 0;
    for (final entry in completions.entries) {
      if (entry.value >= targetPerDay) total++;
    }
    return total;
  }

  /// Returns completion states for the [days] ending on [anchor] (oldest first).
  List<bool> lastDaysStatus(DateTime anchor, int days) {
    final end = dateOnly(anchor);
    return List<bool>.generate(days, (index) {
      final day = end.subtract(Duration(days: days - 1 - index));
      return isCompletedOn(day);
    });
  }

  List<bool> lastSevenDaysStatus(DateTime today) => lastDaysStatus(today, 7);

  /// Counts consecutive scheduled completions ending on [today], or yesterday
  /// if today isn't completed yet. Frozen days preserve the streak without
  /// breaking it.
  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isCompletedOn(cursor) && !isFrozenOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var streak = 0;
    for (var steps = 0; steps < 730; steps++) {
      if (!isScheduledOn(cursor)) {
        cursor = cursor.subtract(const Duration(days: 1));
        continue;
      }
      if (isCompletedOn(cursor)) {
        streak++;
        cursor = cursor.subtract(const Duration(days: 1));
      } else if (isFrozenOn(cursor)) {
        cursor = cursor.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  /// Returns the longest consecutive completed streak recorded for this habit.
  int bestStreak() {
    final doneDates = completedDates
        .map(parseDateKey)
        .whereType<DateTime>()
        .toList()
      ..sort();
    if (doneDates.isEmpty) return 0;

    var best = 1;
    var current = 1;
    for (var i = 1; i < doneDates.length; i++) {
      final prev = doneDates[i - 1];
      final curr = doneDates[i];
      if (_isConsecutiveScheduled(prev, curr)) {
        current++;
        if (current > best) best = current;
      } else if (curr.isAfter(prev)) {
        current = 1;
      }
    }
    return best;
  }

  bool _isConsecutiveScheduled(DateTime earlier, DateTime later) {
    var probe = earlier.add(const Duration(days: 1));
    while (probe.isBefore(later)) {
      if (isScheduledOn(probe) && !isFrozenOn(probe)) {
        return false;
      }
      probe = probe.add(const Duration(days: 1));
    }
    return later.isAfter(earlier);
  }

  /// Returns the completion fraction over the last [days] scheduled days.
  double completionRate(DateTime anchor, int days) {
    final end = dateOnly(anchor);
    var scheduled = 0;
    var done = 0;
    for (var i = 0; i < days; i++) {
      final day = end.subtract(Duration(days: i));
      if (!isScheduledOn(day) || isFrozenOn(day)) continue;
      scheduled++;
      if (isCompletedOn(day)) done++;
    }
    if (scheduled == 0) return 0;
    return done / scheduled;
  }

  Habit copyWith({
    String? id,
    String? title,
    String? cue,
    TimeOfDayBucket? bucket,
    int? colorIndex,
    int? shapeIndex,
    int? iconIndex,
    int? targetPerDay,
    Set<int>? scheduledDays,
    Map<String, int>? completions,
    Set<String>? completedDates,
    Set<String>? freezeDates,
    DateTime? createdAt,
  }) {
    final nextTarget = targetPerDay ?? this.targetPerDay;
    Map<String, int> nextCompletions = completions ?? this.completions;
    if (completedDates != null && completions == null) {
      nextCompletions = {for (final k in completedDates) k: nextTarget};
    }
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      cue: cue ?? this.cue,
      bucket: bucket ?? this.bucket,
      colorIndex: colorIndex ?? this.colorIndex,
      shapeIndex: shapeIndex ?? this.shapeIndex,
      iconIndex: iconIndex ?? this.iconIndex,
      targetPerDay: nextTarget,
      scheduledDays: scheduledDays ?? this.scheduledDays,
      completions: nextCompletions,
      freezeDates: freezeDates ?? this.freezeDates,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    final sortedKeys = completions.keys.toList()..sort();
    final sortedCompletions = <String, int>{
      for (final key in sortedKeys)
        if ((completions[key] ?? 0) > 0) key: completions[key]!,
    };
    final sortedFreezes = freezeDates.toList()..sort();
    final sortedDays = scheduledDays.toList()..sort();
    final sortedCompletedDates = completedDates.toList()..sort();

    return {
      'id': id,
      'title': title,
      'cue': cue,
      'bucket': bucket.name,
      'colorIndex': colorIndex,
      'shapeIndex': shapeIndex,
      'iconIndex': iconIndex,
      'targetPerDay': targetPerDay,
      'scheduledDays': sortedDays,
      'completions': sortedCompletions,
      'completedDates': sortedCompletedDates,
      'freezeDates': sortedFreezes,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Habit.fromJson(Map<String, dynamic> json) {
    final target = (json['targetPerDay'] as int? ?? 1).clamp(1, 20);
    final rawCompletions = json['completions'];
    final parsedCompletions = <String, int>{};

    if (rawCompletions is Map) {
      for (final entry in rawCompletions.entries) {
        if (entry.key is String && entry.value is num) {
          final count = (entry.value as num).toInt();
          if (count > 0) parsedCompletions[entry.key as String] = count;
        }
      }
    } else if (json['completedDates'] is List) {
      for (final rawDate in json['completedDates'] as List) {
        if (rawDate is String) parsedCompletions[rawDate] = target;
      }
    }

    final rawDays = json['scheduledDays'];
    final parsedDays = rawDays is List
        ? rawDays.whereType<int>().where((d) => d >= 1 && d <= 7).toSet()
        : <int>{1, 2, 3, 4, 5, 6, 7};

    final rawFreezes = json['freezeDates'];
    final parsedFreezes =
        rawFreezes is List ? rawFreezes.whereType<String>().toSet() : <String>{};

    final createdRaw = json['createdAt'];
    final createdAt = createdRaw is String
        ? (DateTime.tryParse(createdRaw) ?? DateTime.now())
        : DateTime.now();

    return Habit(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Habit',
      cue: json['cue'] as String? ?? '',
      bucket: TimeOfDayBucket.fromName(json['bucket'] as String?),
      colorIndex: json['colorIndex'] as int? ?? 0,
      shapeIndex: json['shapeIndex'] as int? ?? (json['colorIndex'] as int? ?? 0) % 8,
      iconIndex: json['iconIndex'] as int? ?? 0,
      targetPerDay: target,
      scheduledDays: parsedDays.isEmpty ? const {1, 2, 3, 4, 5, 6, 7} : parsedDays,
      completions: parsedCompletions,
      freezeDates: parsedFreezes,
      createdAt: createdAt,
    );
  }
}
