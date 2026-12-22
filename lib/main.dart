import 'package:material_ui/material_ui.dart';

import 'controllers/habit_controller.dart';
import 'data/habit_storage.dart';
import 'screens/home_screen.dart';
import 'theme/habit_palette.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final controller = HabitController(storage: HabitStorage());
  controller.load();
  runApp(HabitStreakApp(controller: controller));
}

class HabitStreakApp extends StatelessWidget {
  const HabitStreakApp({super.key, required this.controller});

  final HabitController controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Habit Streak',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: HabitPalette.buildTheme(Brightness.light),
      darkTheme: HabitPalette.buildTheme(Brightness.dark),
      home: HomeScreen(controller: controller),
    );
  }
}
