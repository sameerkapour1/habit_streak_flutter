import 'package:flutter/foundation.dart';

import '../data/habit_storage.dart';
import '../models/habit.dart';

class HabitController extends ChangeNotifier {
  HabitController({
    required this._storage,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final HabitStorage _storage;
  final DateTime Function() _now;

  final List<Habit> _habits = [];
  bool _isLoading = true;
  String? _errorMessage;

  List<Habit> get habits => List.unmodifiable(_habits);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime get today => dateOnly(_now());

  int get totalCount => _habits.length;

  int get completedTodayCount {
    final currentDay = today;
    return _habits.where((h) => h.isCompletedOn(currentDay)).length;
  }

  double get completionProgress {
    if (_habits.isEmpty) return 0;
    return completedTodayCount / _habits.length;
  }

  int get longestActiveStreak {
    final currentDay = today;
    var longest = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(currentDay);
      if (streak > longest) longest = streak;
    }
    return longest;
  }

  Future<void> load() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final stored = await _storage.loadHabits();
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
    required int colorIndex,
    required int iconIndex,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;

    final timestamp = _now();
    final habit = Habit(
      id: timestamp.microsecondsSinceEpoch.toString(),
      title: trimmed,
      colorIndex: colorIndex,
      iconIndex: iconIndex,
      completedDates: const <String>{},
      createdAt: timestamp,
    );

    _habits.add(habit);
    notifyListeners();
    await _persist();
  }

  Future<bool> toggleToday(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return false;

    final habit = _habits[index];
    final key = formatDateKey(today);
    final updatedDates = Set<String>.from(habit.completedDates);
    final nowCompleted = updatedDates.add(key);
    if (!nowCompleted) {
      updatedDates.remove(key);
    }

    _habits[index] = habit.copyWith(completedDates: updatedDates);
    notifyListeners();
    await _persist();
    return nowCompleted;
  }

  Future<(Habit, int)?> deleteHabit(String id) async {
    final index = _habits.indexWhere((h) => h.id == id);
    if (index == -1) return null;

    final removed = _habits.removeAt(index);
    notifyListeners();
    await _persist();
    return (removed, index);
  }

  Future<void> restoreHabit(Habit habit, int index) async {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    try {
      await _storage.saveHabits(_habits);
      _errorMessage = null;
    } catch (error) {
      _errorMessage = 'Could not save changes locally.';
      debugPrint('HabitController._persist error: $error');
      notifyListeners();
    }
  }

  static List<Habit> _buildStarterHabits(DateTime today) {
    final yesterdayKey = formatDateKey(today.subtract(const Duration(days: 1)));
    final twoDaysAgoKey = formatDateKey(today.subtract(const Duration(days: 2)));
    return [
      Habit(
        id: 'starter-water',
        title: 'Drink 2L of water',
        colorIndex: 0,
        iconIndex: 0,
        completedDates: {yesterdayKey, twoDaysAgoKey},
        createdAt: today.subtract(const Duration(days: 3)),
      ),
      Habit(
        id: 'starter-move',
        title: '20-minute walk',
        colorIndex: 1,
        iconIndex: 1,
        completedDates: {yesterdayKey},
        createdAt: today.subtract(const Duration(days: 2)),
      ),
      Habit(
        id: 'starter-read',
        title: 'Read 10 pages',
        colorIndex: 2,
        iconIndex: 2,
        completedDates: const <String>{},
        createdAt: today.subtract(const Duration(days: 1)),
      ),
    ];
  }
}
