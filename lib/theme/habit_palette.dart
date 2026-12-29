import 'package:dynamic_color/dynamic_color.dart';
import 'package:material_ui/material_ui.dart';

/// M3 Expressive corner-radius tokens (in dp).
abstract final class ExpressiveRadius {
  static const double none = 0;
  static const double xs = 4;
  static const double innerGroup = 6;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double lgIncreased = 20;
  static const double outerGroup = 24;
  static const double xl = 28;
  static const double xlIncreased = 32;
  static const double xxl = 48;
  static const double full = 999;

  /// Gap between adjacent items in a segmented M3 Expressive group.
  static const double groupGap = 3;

  /// Returns outer-rounded, inner-tight corners for a segmented card group.
  static BorderRadius groupedCard({
    required bool isFirst,
    required bool isLast,
  }) {
    final top = Radius.circular(isFirst ? outerGroup : innerGroup);
    final bottom = Radius.circular(isLast ? outerGroup : innerGroup);
    return BorderRadius.vertical(top: top, bottom: bottom);
  }
}

class BrandPaletteOption {
  const BrandPaletteOption({
    required this.name,
    required this.seed,
  });

  final String name;
  final Color seed;
}

class HabitShapeOption {
  const HabitShapeOption({
    required this.name,
    required this.polygon,
  });

  final String name;
  final RoundedPolygon polygon;
}

/// Curated M3 Expressive palettes, shapes, and tree-shake-safe rounded icons.
class HabitPalette {
  HabitPalette._();

  static const List<BrandPaletteOption> brandPalettes = [
    BrandPaletteOption(name: 'Fidala', seed: Color(0xFF7C00FF)),
    BrandPaletteOption(name: 'Teal', seed: Color(0xFF0F766E)),
    BrandPaletteOption(name: 'Coral', seed: Color(0xFFC2410C)),
    BrandPaletteOption(name: 'Ocean', seed: Color(0xFF0369A1)),
    BrandPaletteOption(name: 'Matcha', seed: Color(0xFF3F6212)),
  ];

  static const List<Color> colors = [
    Color(0xFF0284C7), // Sky
    Color(0xFF059669), // Emerald
    Color(0xFF4F46E5), // Indigo
    Color(0xFFD97706), // Amber
    Color(0xFFE11D48), // Rose
    Color(0xFF7C3AED), // Violet
    Color(0xFF0D9488), // Teal
    Color(0xFFEA580C), // Tangerine
  ];

  static const List<String> colorNames = [
    'Sky',
    'Emerald',
    'Indigo',
    'Amber',
    'Rose',
    'Violet',
    'Teal',
    'Tangerine',
  ];

  static final List<HabitShapeOption> shapes = [
    HabitShapeOption(name: 'Cookie', polygon: MaterialShapes.cookie9Sided),
    HabitShapeOption(name: 'Clover', polygon: MaterialShapes.clover4Leaf),
    HabitShapeOption(name: 'Flower', polygon: MaterialShapes.flower),
    HabitShapeOption(name: 'Burst', polygon: MaterialShapes.softBurst),
    HabitShapeOption(name: 'Gem', polygon: MaterialShapes.gem),
    HabitShapeOption(name: 'Puffy', polygon: MaterialShapes.puffy),
    HabitShapeOption(name: 'Arch', polygon: MaterialShapes.bun),
    HabitShapeOption(name: 'Heart', polygon: MaterialShapes.heart),
  ];

  static const List<IconData> icons = [
    Icons.water_drop_rounded,
    Icons.directions_walk_rounded,
    Icons.bolt_rounded,
    Icons.menu_book_rounded,
    Icons.fitness_center_rounded,
    Icons.self_improvement_rounded,
    Icons.bedtime_rounded,
    Icons.code_rounded,
    Icons.eco_rounded,
    Icons.edit_note_rounded,
    Icons.music_note_rounded,
    Icons.star_rounded,
  ];

  static const List<String> iconNames = [
    'Water',
    'Walk',
    'Focus',
    'Read',
    'Workout',
    'Calm',
    'Sleep',
    'Code',
    'Nature',
    'Journal',
    'Music',
    'Goal',
  ];

  static Color colorAt(int index) {
    if (index < 0 || index >= colors.length) return colors.first;
    return colors[index];
  }

  /// Harmonizes a habit's signature color with the active M3 theme primary.
  static Color harmonizedColorAt(int index, ColorScheme scheme) {
    return colorAt(index).harmonizeWith(scheme.primary);
  }

  static RoundedPolygon shapeAt(int index) {
    if (index < 0 || index >= shapes.length) return shapes.first.polygon;
    return shapes[index].polygon;
  }

  static IconData iconAt(int index) {
    if (index < 0 || index >= icons.length) return icons.last;
    return icons[index];
  }

  /// Hero badge evolves geometrically as today's completion climbs to 100%.
  static RoundedPolygon heroShapeForProgress(double progress) {
    if (progress <= 0.01) return MaterialShapes.circle;
    if (progress < 0.34) return MaterialShapes.cookie6Sided;
    if (progress < 0.67) return MaterialShapes.clover4Leaf;
    if (progress < 1.0) return MaterialShapes.softBurst;
    return MaterialShapes.flower;
  }

  static ColorScheme resolveColorScheme({
    required Brightness brightness,
    required int paletteIndex,
    required bool useDynamicColor,
    required bool highContrast,
    ColorScheme? dynamicScheme,
  }) {
    final seed = useDynamicColor && dynamicScheme != null
        ? dynamicScheme.primary
        : brandPalettes[paletteIndex.clamp(0, brandPalettes.length - 1)].seed;

    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.vibrant,
      contrastLevel: highContrast ? 0.5 : 0.0,
    );
    return scheme;
  }

  static ThemeData buildTheme({
    required Brightness brightness,
    required ColorScheme colorScheme,
  }) {
    final baseText = Typography.material2021(
      platform: TargetPlatform.android,
    ).englishLike.apply(
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface,
        );

    final textTheme = baseText.copyWith(
      displayLarge: baseText.displayLarge?.copyWith(letterSpacing: -1.0),
      displayMedium: baseText.displayMedium?.copyWith(letterSpacing: -0.6),
      headlineLarge: baseText.headlineLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      headlineMedium: baseText.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
      ),
      titleLarge: baseText.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
      titleMedium: baseText.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      labelLarge: baseText.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      displayLargeEmphasized: baseText.displayLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -1.4,
        height: 1.05,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      displayMediumEmphasized: baseText.displayMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -1.0,
        height: 1.08,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      displaySmallEmphasized: baseText.displaySmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.8,
        height: 1.1,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      headlineLargeEmphasized: baseText.headlineLarge?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.7,
        height: 1.12,
      ),
      headlineMediumEmphasized: baseText.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        height: 1.15,
      ),
      titleLargeEmphasized: baseText.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
      ),
      titleMediumEmphasized: baseText.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.1,
      ),
      labelLargeEmphasized: baseText.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
      labelMediumEmphasized: baseText.labelMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surface,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ExpressiveRadius.outerGroup),
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: colorScheme.outlineVariant,
        dragHandleSize: const Size(42, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(ExpressiveRadius.xlIncreased),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ExpressiveRadius.xl),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onInverseSurface,
          fontWeight: FontWeight.w500,
        ),
        actionTextColor: colorScheme.inversePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(ExpressiveRadius.lgIncreased),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbIcon: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Icon(
              Icons.check_rounded,
              size: 16,
              color: colorScheme.primary,
            );
          }
          return null;
        }),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: colorScheme.primary,
        inactiveTrackColor: colorScheme.surfaceContainerHighest,
        thumbColor: colorScheme.primary,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearTrackColor: colorScheme.surfaceContainerHighest,
        circularTrackColor: colorScheme.surfaceContainerHighest,
      ),
    );
  }
}
