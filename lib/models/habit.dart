import 'package:flutter/foundation.dart';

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

@immutable
class Habit {
  const Habit({
    required this.id,
    required this.title,
    required this.colorIndex,
    required this.iconIndex,
    required this.completedDates,
    required this.createdAt,
  });

  final String id;
  final String title;
  final int colorIndex;
  final int iconIndex;
  final Set<String> completedDates;
  final DateTime createdAt;

  bool isCompletedOn(DateTime date) => completedDates.contains(formatDateKey(date));

  /// Returns completion states for the 7 days ending on [today] (oldest first).
  List<bool> lastSevenDaysStatus(DateTime today) {
    final anchor = dateOnly(today);
    return List<bool>.generate(7, (index) {
      final day = anchor.subtract(Duration(days: 6 - index));
      return isCompletedOn(day);
    });
  }

  /// Counts consecutive completed days ending on [today], or yesterday if
  /// today has not been completed yet so active streaks stay visible.
  int currentStreak(DateTime today) {
    final anchor = dateOnly(today);
    var cursor = anchor;
    if (!isCompletedOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!isCompletedOn(cursor)) return 0;
    }

    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Returns the longest consecutive streak recorded for this habit.
  int bestStreak() {
    final dates = completedDates
        .map(parseDateKey)
        .whereType<DateTime>()
        .toList()
      ..sort();
    if (dates.isEmpty) return 0;

    var best = 1;
    var current = 1;
    for (var i = 1; i < dates.length; i++) {
      final diff = dates[i].difference(dates[i - 1]).inDays;
      if (diff == 1) {
        current++;
        if (current > best) best = current;
      } else if (diff > 1) {
        current = 1;
      }
    }
    return best;
  }

  Habit copyWith({
    String? id,
    String? title,
    int? colorIndex,
    int? iconIndex,
    Set<String>? completedDates,
    DateTime? createdAt,
  }) {
    return Habit(
      id: id ?? this.id,
      title: title ?? this.title,
      colorIndex: colorIndex ?? this.colorIndex,
      iconIndex: iconIndex ?? this.iconIndex,
      completedDates: completedDates ?? this.completedDates,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    final sortedDates = completedDates.toList()..sort();
    return {
      'id': id,
      'title': title,
      'colorIndex': colorIndex,
      'iconIndex': iconIndex,
      'completedDates': sortedDates,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Habit.fromJson(Map<String, dynamic> json) {
    final rawDates = json['completedDates'];
    final parsedDates = rawDates is List
        ? rawDates.whereType<String>().toSet()
        : <String>{};
    final createdRaw = json['createdAt'];
    final createdAt = createdRaw is String
        ? (DateTime.tryParse(createdRaw) ?? DateTime.now())
        : DateTime.now();

    return Habit(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Habit',
      colorIndex: json['colorIndex'] as int? ?? 0,
      iconIndex: json['iconIndex'] as int? ?? 0,
      completedDates: parsedDates,
      createdAt: createdAt,
    );
  }
}
