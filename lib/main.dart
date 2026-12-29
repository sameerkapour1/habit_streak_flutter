import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'controllers/habit_controller.dart';
import 'data/habit_storage.dart';
import 'screens/home_screen.dart';
import 'theme/habit_palette.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  final controller = HabitController(storage: HabitStorage());
  controller.load();
  runApp(HabitStreakApp(controller: controller));
}

class HabitStreakApp extends StatelessWidget {
  const HabitStreakApp({super.key, required this.controller});

  final HabitController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final settings = controller.settings;
        return DynamicColorBuilder(
          builder: (lightDynamic, darkDynamic) {
            final lightScheme = HabitPalette.resolveColorScheme(
              brightness: Brightness.light,
              paletteIndex: settings.paletteIndex,
              useDynamicColor: settings.useDynamicColor,
              highContrast: settings.highContrast,
              dynamicScheme: lightDynamic,
            );
            final darkScheme = HabitPalette.resolveColorScheme(
              brightness: Brightness.dark,
              paletteIndex: settings.paletteIndex,
              useDynamicColor: settings.useDynamicColor,
              highContrast: settings.highContrast,
              dynamicScheme: darkDynamic,
            );

            return MaterialApp(
              title: 'Habit Streak',
              debugShowCheckedModeBanner: false,
              themeMode: settings.themeMode,
              theme: HabitPalette.buildTheme(
                brightness: Brightness.light,
                colorScheme: lightScheme,
              ),
              darkTheme: HabitPalette.buildTheme(
                brightness: Brightness.dark,
                colorScheme: darkScheme,
              ),
              home: AnnotatedRegion<SystemUiOverlayStyle>(
                value: const SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: Colors.transparent,
                ),
                child: HomeScreen(controller: controller),
              ),
            );
          },
        );
      },
    );
  }
}
