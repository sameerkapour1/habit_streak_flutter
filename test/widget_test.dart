import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:habit_streak/controllers/habit_controller.dart';
import 'package:habit_streak/data/habit_storage.dart';
import 'package:habit_streak/main.dart';
import 'package:habit_streak/models/habit.dart';
import 'package:habit_streak/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final fixedToday = DateTime(2026, 12, 22);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Habit model streaks', () {
    test('counts active streak ending today or yesterday', () {
      final habit = Habit(
        id: '1',
        title: 'Walk',
        colorIndex: 1,
        iconIndex: 1,
        completedDates: const {
          '2026-12-19',
          '2026-12-20',
          '2026-12-21',
        },
        createdAt: DateTime(2026, 12, 1),
      );

      expect(habit.currentStreak(fixedToday), 3);
      expect(habit.bestStreak(), 3);

      final withToday = habit.copyWith(
        completedDates: {...habit.completedDates, '2026-12-22'},
      );
      expect(withToday.currentStreak(fixedToday), 4);
      expect(withToday.bestStreak(), 4);
    });

    test('returns 0 current streak when missed yesterday and today', () {
      final habit = Habit(
        id: '2',
        title: 'Read',
        colorIndex: 2,
        iconIndex: 2,
        completedDates: const {
          '2026-12-18',
          '2026-12-19',
          '2026-12-20',
        },
        createdAt: DateTime(2026, 12, 1),
      );

      expect(habit.currentStreak(fixedToday), 0);
      expect(habit.bestStreak(), 3);
    });

    test('serializes to and from JSON accurately', () {
      final original = Habit(
        id: 'abc',
        title: 'Water',
        colorIndex: 0,
        iconIndex: 0,
        completedDates: const {'2026-12-21', '2026-12-22'},
        createdAt: DateTime(2026, 12, 20, 8, 30),
      );

      final restored = Habit.fromJson(original.toJson());
      expect(restored.id, original.id);
      expect(restored.title, original.title);
      expect(restored.colorIndex, original.colorIndex);
      expect(restored.iconIndex, original.iconIndex);
      expect(restored.completedDates, original.completedDates);
      expect(restored.createdAt, original.createdAt);
    });
  });

  group('HabitController persistence', () {
    test('seeds starter habits on first launch and keeps empty list after clear', () async {
      final controller = HabitController(
        storage: HabitStorage(),
        now: () => fixedToday,
      );
      await controller.load();
      expect(controller.habits.length, 3);

      for (final habit in List<Habit>.from(controller.habits)) {
        await controller.deleteHabit(habit.id);
      }
      expect(controller.habits, isEmpty);

      final reloaded = HabitController(
        storage: HabitStorage(),
        now: () => fixedToday,
      );
      await reloaded.load();
      expect(reloaded.habits, isEmpty);
    });

    test('adds, toggles, deletes, and restores habits', () async {
      final controller = HabitController(
        storage: HabitStorage(),
        now: () => fixedToday,
      );
      await controller.load();
      await controller.addHabit(
        title: 'Stretch',
        colorIndex: 3,
        iconIndex: 4,
      );
      final added = controller.habits.last;
      expect(added.title, 'Stretch');

      final completed = await controller.toggleToday(added.id);
      expect(completed, isTrue);
      expect(controller.habits.last.isCompletedOn(fixedToday), isTrue);

      final deleted = await controller.deleteHabit(added.id);
      expect(deleted, isNotNull);
      expect(controller.habits.any((h) => h.id == added.id), isFalse);

      await controller.restoreHabit(deleted!.$1, deleted.$2);
      expect(controller.habits.any((h) => h.id == added.id), isTrue);
    });
  });

  group('HabitStreakApp widget tests', () {
    testWidgets('renders starter habits, toggles completion, and adds a habit', (tester) async {
      final controller = HabitController(
        storage: HabitStorage(),
        now: () => fixedToday,
      );
      await controller.load();

      await tester.pumpWidget(HabitStreakApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('Habit Streak'), findsOneWidget);
      expect(find.text('Drink 2L of water'), findsOneWidget);
      expect(find.text('0 of 3 completed'), findsOneWidget);

      await tester.tap(find.byTooltip('Complete today').first);
      await tester.pumpAndSettle();

      expect(find.text('1 of 3 completed'), findsOneWidget);

      await tester.tap(find.text('New habit'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Meditate 5 min');
      await tester.tap(find.text('Add habit'));
      await tester.pumpAndSettle();

      expect(find.text('Meditate 5 min'), findsOneWidget);
      expect(find.text('1 of 4 completed'), findsOneWidget);
    });

    testWidgets('uses Cupertino add button on iOS platform', (tester) async {
      final controller = HabitController(
        storage: HabitStorage(),
        now: () => fixedToday,
      );
      await controller.load();

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.iOS, useMaterial3: true),
          home: HomeScreen(controller: controller),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Habit Streak'), findsOneWidget);
      expect(find.byIcon(CupertinoIcons.add_circled_solid), findsOneWidget);
      expect(find.text('New habit'), findsNothing);
    });
  });
}
