import 'package:flutter_test/flutter_test.dart';
import 'package:habit_streak/controllers/habit_controller.dart';
import 'package:habit_streak/data/habit_storage.dart';
import 'package:habit_streak/main.dart';
import 'package:habit_streak/models/habit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final fixedToday = DateTime(2026, 12, 28);

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Habit model M3 Expressive features', () {
    test('tracks streaks across completed and frozen days', () {
      final habit = Habit(
        id: '1',
        title: 'Walk',
        colorIndex: 1,
        iconIndex: 1,
        completedDates: const {'2026-12-25', '2026-12-27'},
        freezeDates: const {'2026-12-26'},
        createdAt: DateTime(2026, 12, 1),
      );

      expect(habit.currentStreak(fixedToday), 2);
      expect(habit.bestStreak(), 2);

      final withToday = habit.copyWith(
        completions: {...habit.completions, '2026-12-28': 1},
      );
      expect(withToday.currentStreak(fixedToday), 3);
      expect(withToday.bestStreak(), 3);
    });

    test('migrates legacy v1 completedDates JSON cleanly', () {
      final legacyJson = {
        'id': 'legacy-1',
        'title': 'Drink water',
        'colorIndex': 0,
        'iconIndex': 0,
        'completedDates': ['2026-12-26', '2026-12-27'],
        'createdAt': '2026-12-20T08:00:00.000',
      };

      final habit = Habit.fromJson(legacyJson);
      expect(habit.title, 'Drink water');
      expect(habit.completedDates, {'2026-12-26', '2026-12-27'});
      expect(habit.bucket, TimeOfDayBucket.anytime);
      expect(habit.targetPerDay, 1);
    });

    test('supports countable habit progress and JSON round-trip', () {
      final original = Habit(
        id: 'water',
        title: 'Hydrate',
        cue: 'One glass every 2h',
        bucket: TimeOfDayBucket.morning,
        colorIndex: 0,
        shapeIndex: 2,
        iconIndex: 0,
        targetPerDay: 6,
        completions: const {'2026-12-28': 3},
        createdAt: DateTime(2026, 12, 20, 8, 30),
      );

      expect(original.progressOn(fixedToday), 0.5);
      expect(original.isCompletedOn(fixedToday), isFalse);

      final restored = Habit.fromJson(original.toJson());
      expect(restored.cue, original.cue);
      expect(restored.bucket, TimeOfDayBucket.morning);
      expect(restored.shapeIndex, 2);
      expect(restored.targetPerDay, 6);
      expect(restored.countOn(fixedToday), 3);
    });
  });

  group('HabitController state & persistence', () {
    test('seeds 4 expressive starter habits and supports countable steppers',
        () async {
      final controller = HabitController(
        storage: HabitStorage(),
        now: () => fixedToday,
      );
      await controller.load();
      expect(controller.habits.length, 4);

      final water = controller.habits.first;
      expect(water.isCountable, isTrue);

      final afterOne = await controller.incrementOnDate(water.id, fixedToday);
      expect(afterOne, 1);
      await controller.decrementOnDate(water.id, fixedToday);
      expect(controller.habits.first.countOn(fixedToday), 0);
    });

    test('loads sample history and computes moods & milestones', () async {
      final controller = HabitController(
        storage: HabitStorage(),
        now: () => fixedToday,
      );
      await controller.load();
      await controller.loadSampleHistory();

      expect(controller.habits.length, 5);
      expect(controller.totalCheckIns, greaterThan(50));
      expect(controller.mostFrequentMood(30), isNotNull);
      expect(
        controller.milestones.where((m) => m.unlocked).length,
        greaterThanOrEqualTo(3),
      );
    });

    test('updates and persists AppSettings', () async {
      final controller = HabitController(
        storage: HabitStorage(),
        now: () => fixedToday,
      );
      await controller.load();
      await controller.updateSettings(
        controller.settings.copyWith(
          themeMode: ThemeMode.dark,
          useDynamicColor: false,
          paletteIndex: 2,
          highContrast: true,
        ),
      );

      final reloaded = HabitController(
        storage: HabitStorage(),
        now: () => fixedToday,
      );
      await reloaded.load();
      expect(reloaded.settings.themeMode, ThemeMode.dark);
      expect(reloaded.settings.useDynamicColor, isFalse);
      expect(reloaded.settings.paletteIndex, 2);
      expect(reloaded.settings.highContrast, isTrue);
    });
  });

  group('M3 Expressive UI navigation & flows', () {
    testWidgets('navigates across Today, Calendar, Insights, and You',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = HabitController(
        storage: HabitStorage(),
        now: () => fixedToday,
      );
      await controller.load();

      await tester.pumpWidget(HabitStreakApp(controller: controller));
      await tester.pumpAndSettle();

      expect(find.text('Hydrate well'), findsOneWidget);
      expect(find.text('0 of 4 done'), findsOneWidget);

      // Open Calendar
      await tester.tap(find.byIcon(Icons.calendar_month_outlined));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('December 2026'), findsOneWidget);

      // Open Insights
      await tester.tap(find.byIcon(Icons.insights_outlined));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Consistency rate'), findsOneWidget);
      expect(find.text('Milestones'), findsOneWidget);

      // Open You / Settings
      await tester.tap(find.byIcon(Icons.palette_outlined));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Material You wallpaper color'), findsOneWidget);
      expect(find.text('Expressive palette'), findsOneWidget);
    });

    testWidgets('toggles binary habit and opens expressive FAB menu',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = HabitController(
        storage: HabitStorage(),
        now: () => fixedToday,
      );
      await controller.load();

      await tester.pumpWidget(HabitStreakApp(controller: controller));
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.bySemanticsLabel('Mark Sunlight walk complete'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('1 of 4 done'), findsOneWidget);

      // Open FAB menu
      await tester.tap(find.byTooltip('Quick actions'));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('From template'), findsOneWidget);
      expect(find.text('Load demo history'), findsOneWidget);
    });

    testWidgets('fits cleanly on compact 360x800 phone width', (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final controller = HabitController(
        storage: HabitStorage(),
        now: () => fixedToday,
      );
      await controller.load();

      await tester.pumpWidget(HabitStreakApp(controller: controller));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Hydrate well'), findsOneWidget);
    });
  });
}
