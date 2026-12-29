import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../data/habit_storage.dart';
import '../models/habit.dart';

class HabitController extends ChangeNotifier {
  HabitController({
    required this._storage,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    _selectedDate = dateOnly(_now());
  }

  final HabitStorage _storage;
  final DateTime Function() _now;

  final List<Habit> _habits = [];
  final Map<String, DailyMood> _moods = {};
  AppSettings _settings = const AppSettings();
  late DateTime _selectedDate;
  TimeOfDayBucket? _bucketFilter;
  bool _isLoading = true;
  String? _errorMessage;
  int _celebrationToken = 0;

  List<Habit> get habits => List.unmodifiable(_habits);
  Map<String, DailyMood> get moods => Map.unmodifiable(_moods);
  AppSettings get settings => _settings;
  DateTime get today => dateOnly(_now());
  DateTime get selectedDate => _selectedDate;
  TimeOfDayBucket? get bucketFilter => _bucketFilter;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get celebrationToken => _celebrationToken;

  bool get isViewingToday => _selectedDate == today;

  int get totalCount => _habits.length;

  List<Habit> habitsForDate(DateTime date) {
    final active = _habits.where((h) => h.isScheduledOn(date)).toList();
    if (!_settings.moveCompletedToBottom) return active;
    final incomplete = active.where((h) => !h.isCompletedOn(date)).toList();
    final complete = active.where((h) => h.isCompletedOn(date)).toList();
    return [...incomplete, ...complete];
  }

  List<Habit> filteredHabitsForDate(DateTime date) {
    final list = habitsForDate(date);
    final filter = _bucketFilter;
    if (filter == null) return list;
    return list.where((h) => h.bucket == filter).toList();
  }

  int completedCountOn(DateTime date) {
    return _habits
        .where((h) => h.isScheduledOn(date) && h.isCompletedOn(date))
        .length;
  }

  int scheduledCountOn(DateTime date) {
    return _habits.where((h) => h.isScheduledOn(date)).length;
  }

  int get completedTodayCount => completedCountOn(today);

  double progressOn(DateTime date) {
    final scheduled = _habits.where((h) => h.isScheduledOn(date)).toList();
    if (scheduled.isEmpty) return 0;
    var sum = 0.0;
    for (final habit in scheduled) {
      sum += habit.progressOn(date);
    }
    return (sum / scheduled.length).clamp(0.0, 1.0);
  }

  double get completionProgress => progressOn(today);

  int get longestActiveStreak {
    final currentDay = today;
    var longest = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(currentDay);
      if (streak > longest) longest = streak;
    }
    return longest;
  }

  int get bestEverStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.bestStreak();
      if (streak > best) best = streak;
    }
    return best;
  }

  int get totalCheckIns {
    var total = 0;
    for (final habit in _habits) {
      total += habit.totalCheckIns;
    }
    return total;
  }

  DailyMood? moodOn(DateTime date) => _moods[formatDateKey(date)];

  DailyMood? mostFrequentMood(int days) {
    final counts = <DailyMood, int>{};
    final end = today;
    for (var i = 0; i < days; i++) {
      final mood = moodOn(end.subtract(Duration(days: i)));
      if (mood != null) counts[mood] = (counts[mood] ?? 0) + 1;
    }
    if (counts.isEmpty) return null;
    DailyMood? winner;
    var maxCount = -1;
    for (final entry in counts.entries) {
      if (entry.value > maxCount) {
        maxCount = entry.value;
        winner = entry.key;
      }
    }
    return winner;
  }

  double overallCompletionRate(int days) {
    final end = today;
    var scheduled = 0;
    var completed = 0;
    for (var i = 0; i < days; i++) {
      final day = end.subtract(Duration(days: i));
      for (final habit in _habits) {
        if (!habit.isScheduledOn(day) || habit.isFrozenOn(day)) continue;
        scheduled++;
        if (habit.isCompletedOn(day)) completed++;
      }
    }
    if (scheduled == 0) return 0;
    return completed / scheduled;
  }

  int perfectDaysCount(int days) {
    final end = today;
    var perfect = 0;
    for (var i = 0; i < days; i++) {
      final day = end.subtract(Duration(days: i));
      final scheduled = scheduledCountOn(day);
      if (scheduled > 0 && completedCountOn(day) == scheduled) {
        perfect++;
      }
    }
    return perfect;
  }

  List<HabitMilestone> get milestones {
    final total = totalCheckIns;
    final best = bestEverStreak;
    final perfect = perfectDaysCount(30);
    final habitCount = _habits.length;

    return [
      HabitMilestone(
        id: 'first-step',
        title: 'First Spark',
        subtitle: 'Complete 1 habit',
        shapeIndex: 1,
        colorIndex: 1,
        iconIndex: 11,
        unlocked: total >= 1,
        progress: (total / 1).clamp(0.0, 1.0),
      ),
      HabitMilestone(
        id: 'three-day',
        title: 'Momentum',
        subtitle: 'Reach a 3-day streak',
        shapeIndex: 3,
        colorIndex: 3,
        iconIndex: 2,
        unlocked: best >= 3,
        progress: (best / 3).clamp(0.0, 1.0),
      ),
      HabitMilestone(
        id: 'seven-day',
        title: 'Full Week',
        subtitle: 'Reach a 7-day streak',
        shapeIndex: 2,
        colorIndex: 2,
        iconIndex: 5,
        unlocked: best >= 7,
        progress: (best / 7).clamp(0.0, 1.0),
      ),
      HabitMilestone(
        id: 'perfect-day',
        title: 'Perfect Day',
        subtitle: 'Finish 100% in a day',
        shapeIndex: 0,
        colorIndex: 0,
        iconIndex: 0,
        unlocked: perfect >= 1,
        progress: (perfect / 1).clamp(0.0, 1.0),
      ),
      HabitMilestone(
        id: 'quarter-century',
        title: '25 Check-ins',
        subtitle: 'Log 25 completions',
        shapeIndex: 4,
        colorIndex: 4,
        iconIndex: 4,
        unlocked: total >= 25,
        progress: (total / 25).clamp(0.0, 1.0),
      ),
      HabitMilestone(
        id: 'routine-builder',
        title: 'Architect',
        subtitle: 'Track 5+ active habits',
        shapeIndex: 7,
        colorIndex: 5,
        iconIndex: 8,
        unlocked: habitCount >= 5,
        progress: (habitCount / 5).clamp(0.0, 1.0),
      ),
    ];
  }

  void hapticLight() {
    if (_settings.hapticsEnabled) {
      HapticFeedback.lightImpact();
    }
  }

  void hapticMedium() {
    if (_settings.hapticsEnabled) {
      HapticFeedback.mediumImpact();
    }
  }

  void hapticSelection() {
    if (_settings.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  void selectDate(DateTime date) {
    final normalized = dateOnly(date);
    if (normalized == _selectedDate) return;
    _selectedDate = normalized;
    hapticSelection();
    notifyListeners();
  }

  void setBucketFilter(TimeOfDayBucket? bucket) {
    if (_bucketFilter == bucket) return;
    _bucketFilter = bucket;
    hapticSelection();
    notifyListeners();
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final stored = await _storage.loadHabits();
      final storedMoods = await _storage.loadMoods();
      final storedSettings = await _storage.loadSettings();

      _moods
        ..clear()
        ..addAll(storedMoods);
      _settings = storedSettings;

      _habits.clear();
      if (stored == null) {
        final seeded = _buildStarterHabits(today);
        _habits.addAll(seeded);
        await _storage.saveHabits(_habits);
      } else {
        _habits.addAll(stored);
      }
    } catch (error) {
      _errorMessage = 'Could not load saved habits.';
      debugPrint('HabitController.load error: $error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addHabit({
    required String title,
    String cue = '',
    TimeOfDayBucket bucket = TimeOfDayBucket.anytime,
    required int colorIndex,
    int? shapeIndex,
    required int iconIndex,
    int targetPerDay = 1,
    Set<int>? scheduledDays,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    final timestamp = _now();
    final habit = Habit(
      id: '${timestamp.microsecondsSinceEpoch}-${_habits.length}',
      title: trimmed,
      cue: cue.trim(),
      bucket: bucket,
      colorIndex: colorIndex,
      shapeIndex: shapeIndex ?? (colorIndex % 8),
      iconIndex: iconIndex,
      targetPerDay: targetPerDay.clamp(1, 20),
      scheduledDays: scheduledDays ?? const {1, 2, 3, 4, 5, 6, 7},
      createdAt: timestamp,
    );

    _habits.add(habit);
    hapticMedium();
    notifyListeners();
    await _persistHabits();
  }

  Future<void> updateHabit(Habit updated) async {
    final index = _habits.indexWhere((h) => h.id == updated.id);
    if (index == -1) return;
    _habits[index] = updated;
    hapticLight();
    notifyListeners();
    await _persistHabits();
  }

  Future<bool> toggleToday(String id) => toggleOnDate(id, today);

  Future<bool> toggleOnDate(String id, DateTime date) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return false;

    final prevProgress = progressOn(today);
    final habit = _habits[index];
    final key = formatDateKey(date);
    final nextCompletions = Map<String, int>.from(habit.completions);
    final nextFreezes = Set<String>.from(habit.freezeDates)..remove(key);
    final wasDone = habit.isCompletedOn(date);

    if (wasDone) {
      nextCompletions.remove(key);
    } else {
      nextCompletions[key] = habit.targetPerDay;
    }

    _habits[index] = habit.copyWith(
      completions: nextCompletions,
      freezeDates: nextFreezes,
    );
    _checkCelebration(prevProgress, date);
    notifyListeners();
    await _persistHabits();
    return !wasDone;
  }

  Future<int> incrementOnDate(String id, DateTime date) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return 0;

    final prevProgress = progressOn(today);
    final habit = _habits[index];
    final key = formatDateKey(date);
    final nextCompletions = Map<String, int>.from(habit.completions);
    final nextFreezes = Set<String>.from(habit.freezeDates)..remove(key);
    final current = nextCompletions[key] ?? 0;
    final next = current >= habit.targetPerDay ? 0 : current + 1;

    if (next == 0) {
      nextCompletions.remove(key);
    } else {
      nextCompletions[key] = next;
    }

    _habits[index] = habit.copyWith(
      completions: nextCompletions,
      freezeDates: nextFreezes,
    );
    _checkCelebration(prevProgress, date);
    notifyListeners();
    await _persistHabits();
    return next;
  }

  Future<void> decrementOnDate(String id, DateTime date) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return;

    final habit = _habits[index];
    final key = formatDateKey(date);
    final nextCompletions = Map<String, int>.from(habit.completions);
    final current = nextCompletions[key] ?? 0;
    if (current <= 0) return;

    if (current == 1) {
      nextCompletions.remove(key);
    } else {
      nextCompletions[key] = current - 1;
    }

    _habits[index] = habit.copyWith(completions: nextCompletions);
    notifyListeners();
    await _persistHabits();
  }

  Future<bool> toggleFreezeOnDate(String id, DateTime date) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return false;

    final habit = _habits[index];
    final key = formatDateKey(date);
    final nextFreezes = Set<String>.from(habit.freezeDates);
    final frozen = nextFreezes.add(key);
    if (!frozen) nextFreezes.remove(key);

    final nextCompletions = Map<String, int>.from(habit.completions);
    if (frozen) nextCompletions.remove(key);

    _habits[index] = habit.copyWith(
      freezeDates: nextFreezes,
      completions: nextCompletions,
    );
    hapticLight();
    notifyListeners();
    await _persistHabits();
    return frozen;
  }

  void _checkCelebration(double prevTodayProgress, DateTime modifiedDate) {
    final newProgress = progressOn(today);
    if (dateOnly(modifiedDate) == today &&
        prevTodayProgress < 1.0 &&
        newProgress >= 1.0 &&
        scheduledCountOn(today) > 0) {
      _celebrationToken++;
      hapticMedium();
    }
  }

  Future<void> setMoodForDate(DateTime date, DailyMood? mood) async {
    final key = formatDateKey(date);
    if (mood == null || _moods[key] == mood) {
      _moods.remove(key);
    } else {
      _moods[key] = mood;
    }
    hapticSelection();
    notifyListeners();
    await _persistMoods();
  }

  Future<void> updateSettings(AppSettings next) async {
    _settings = next;
    notifyListeners();
    await _storage.saveSettings(next);
  }

  Future<(Habit, int)?> deleteHabit(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return null;

    final removed = _habits.removeAt(index);
    notifyListeners();
    await _persistHabits();
    return (removed, index);
  }

  Future<void> restoreHabit(Habit habit, int index) async {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
    await _persistHabits();
  }

  String exportBackupJson() {
    return _storage.exportBackupJson(
      habits: _habits,
      moods: _moods,
      settings: _settings,
    );
  }

  /// Populates 28 days of realistic history so Calendar and Insights shine.
  Future<void> loadSampleHistory() async {
    final anchor = today;
    final seeded = _buildRichSampleHabits(anchor);
    _habits
      ..clear()
      ..addAll(seeded);

    _moods.clear();
    const cycle = [
      DailyMood.energized,
      DailyMood.steady,
      DailyMood.grateful,
      DailyMood.steady,
      DailyMood.energized,
      DailyMood.tired,
      DailyMood.grateful,
    ];
    for (var i = 1; i <= 21; i++) {
      final day = anchor.subtract(Duration(days: i));
      _moods[formatDateKey(day)] = cycle[i % cycle.length];
    }

    hapticMedium();
    notifyListeners();
    await Future.wait([_persistHabits(), _persistMoods()]);
  }

  Future<void> resetToStarters() async {
    _habits
      ..clear()
      ..addAll(_buildStarterHabits(today));
    _moods.clear();
    _selectedDate = today;
    _bucketFilter = null;
    notifyListeners();
    await Future.wait([_persistHabits(), _persistMoods()]);
  }

  Future<void> _persistHabits() async {
    try {
      await _storage.saveHabits(_habits);
      _errorMessage = null;
    } catch (error) {
      _errorMessage = 'Could not save changes locally.';
      debugPrint('HabitController._persistHabits error: $error');
      notifyListeners();
    }
  }

  Future<void> _persistMoods() async {
    try {
      await _storage.saveMoods(_moods);
    } catch (error) {
      debugPrint('HabitController._persistMoods error: $error');
    }
  }

  static List<Habit> _buildStarterHabits(DateTime today) {
    final y1 = formatDateKey(today.subtract(const Duration(days: 1)));
    final y2 = formatDateKey(today.subtract(const Duration(days: 2)));
    final y3 = formatDateKey(today.subtract(const Duration(days: 3)));
    return [
      Habit(
        id: 'starter-water',
        title: 'Hydrate well',
        cue: 'One glass every 2 hours',
        bucket: TimeOfDayBucket.morning,
        colorIndex: 0,
        shapeIndex: 0,
        iconIndex: 0,
        targetPerDay: 6,
        completions: {y1: 6, y2: 6, y3: 6},
        createdAt: today.subtract(const Duration(days: 5)),
      ),
      Habit(
        id: 'starter-move',
        title: 'Sunlight walk',
        cue: '20 min outdoors after breakfast',
        bucket: TimeOfDayBucket.morning,
        colorIndex: 1,
        shapeIndex: 1,
        iconIndex: 1,
        targetPerDay: 1,
        completions: {y1: 1, y2: 1},
        createdAt: today.subtract(const Duration(days: 4)),
      ),
      Habit(
        id: 'starter-focus',
        title: 'Deep focus block',
        cue: '2 distraction-free sprints',
        bucket: TimeOfDayBucket.afternoon,
        colorIndex: 2,
        shapeIndex: 3,
        iconIndex: 2,
        targetPerDay: 2,
        completions: {y1: 2, y3: 2},
        createdAt: today.subtract(const Duration(days: 4)),
      ),
      Habit(
        id: 'starter-read',
        title: 'Read before bed',
        cue: '10 pages, screens away',
        bucket: TimeOfDayBucket.evening,
        colorIndex: 3,
        shapeIndex: 2,
        iconIndex: 3,
        targetPerDay: 1,
        completions: {y1: 1},
        createdAt: today.subtract(const Duration(days: 3)),
      ),
    ];
  }

  static List<Habit> _buildRichSampleHabits(DateTime today) {
    Map<String, int> genHistory(int target, List<int> missedOffsets) {
      final map = <String, int>{};
      for (var i = 1; i <= 27; i++) {
        if (missedOffsets.contains(i)) continue;
        map[formatDateKey(today.subtract(Duration(days: i)))] = target;
      }
      return map;
    }

    return [
      Habit(
        id: 'sample-water',
        title: 'Hydrate well',
        cue: 'One glass every 2 hours',
        bucket: TimeOfDayBucket.morning,
        colorIndex: 0,
        shapeIndex: 0,
        iconIndex: 0,
        targetPerDay: 6,
        completions: {
          ...genHistory(6, [6, 13, 21]),
          formatDateKey(today): 4,
        },
        createdAt: today.subtract(const Duration(days: 30)),
      ),
      Habit(
        id: 'sample-walk',
        title: 'Sunlight walk',
        cue: '20 min outdoors after breakfast',
        bucket: TimeOfDayBucket.morning,
        colorIndex: 1,
        shapeIndex: 1,
        iconIndex: 1,
        targetPerDay: 1,
        completions: {
          ...genHistory(1, [4, 10, 15, 24]),
          formatDateKey(today): 1,
        },
        createdAt: today.subtract(const Duration(days: 30)),
      ),
      Habit(
        id: 'sample-focus',
        title: 'Deep focus block',
        cue: '2 distraction-free sprints',
        bucket: TimeOfDayBucket.afternoon,
        colorIndex: 2,
        shapeIndex: 3,
        iconIndex: 2,
        targetPerDay: 2,
        scheduledDays: const {1, 2, 3, 4, 5},
        completions: {
          ...genHistory(2, [3, 9, 14, 18, 22]),
          formatDateKey(today): 1,
        },
        createdAt: today.subtract(const Duration(days: 30)),
      ),
      Habit(
        id: 'sample-read',
        title: 'Read before bed',
        cue: '10 pages, screens away',
        bucket: TimeOfDayBucket.evening,
        colorIndex: 3,
        shapeIndex: 2,
        iconIndex: 3,
        targetPerDay: 1,
        completions: genHistory(1, [7, 16, 20]),
        freezeDates: {formatDateKey(today.subtract(const Duration(days: 7)))},
        createdAt: today.subtract(const Duration(days: 30)),
      ),
      Habit(
        id: 'sample-calm',
        title: 'Box breathing',
        cue: '5 calm minutes to reset',
        bucket: TimeOfDayBucket.evening,
        colorIndex: 5,
        shapeIndex: 5,
        iconIndex: 5,
        targetPerDay: 1,
        completions: {
          ...genHistory(1, [5, 8, 12, 19, 25]),
          formatDateKey(today): 1,
        },
        createdAt: today.subtract(const Duration(days: 30)),
      ),
    ];
  }
}
