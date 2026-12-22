import 'package:material_ui/material_ui.dart';

/// Curated colors and constant Material icons safe for release tree-shaking.
class HabitPalette {
  HabitPalette._();

  static const Color seedColor = Color(0xFF0F766E);

  static const List<Color> colors = [
    Color(0xFF0EA5E9), // Sky
    Color(0xFF10B981), // Emerald
    Color(0xFF6366F1), // Indigo
    Color(0xFFF59E0B), // Amber
    Color(0xFFF43F5E), // Rose
    Color(0xFF8B5CF6), // Violet
  ];

  static const List<String> colorNames = [
    'Sky',
    'Emerald',
    'Indigo',
    'Amber',
    'Rose',
    'Violet',
  ];

  static const List<IconData> icons = [
    Icons.water_drop_rounded,
    Icons.directions_walk_rounded,
    Icons.menu_book_rounded,
    Icons.fitness_center_rounded,
    Icons.self_improvement_rounded,
    Icons.bedtime_rounded,
    Icons.code_rounded,
    Icons.check_circle_rounded,
  ];

  static const List<String> iconNames = [
    'Water',
    'Walk',
    'Read',
    'Workout',
    'Mindfulness',
    'Sleep',
    'Code',
    'General',
  ];

  static Color colorAt(int index) {
    if (index < 0 || index >= colors.length) return colors.first;
    return colors[index];
  }

  static IconData iconAt(int index) {
    if (index < 0 || index >= icons.length) return icons.last;
    return icons[index];
  }

  static ThemeData buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: isDark
          ? const Color(0xFF0B1214)
          : const Color(0xFFF4F7F6),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: isDark ? const Color(0xFF131E21) : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isDark
                ? Colors.white.withValues(alpha: 0.07)
                : Colors.black.withValues(alpha: 0.06),
          ),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
