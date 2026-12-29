import 'package:material_ui/material_ui.dart';

import '../controllers/habit_controller.dart';
import '../theme/habit_palette.dart';
import '../widgets/expressive_components.dart';
import '../widgets/wavy_progress_indicator.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({
    super.key,
    required this.controller,
  });

  final HabitController controller;

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  int _rangeDays = 7;

  static const List<String> _dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final today = controller.today;
    final overallRate = controller.overallCompletionRate(_rangeDays);
    final overallPct = (overallRate * 100).round();
    final topMood = controller.mostFrequentMood(_rangeDays);
    final perfectDays = controller.perfectDaysCount(_rangeDays);
    final milestones = controller.milestones;

    final sortedHabits = List.of(controller.habits)
      ..sort(
        (a, b) => b
            .completionRate(today, _rangeDays)
            .compareTo(a.completionRate(today, _rangeDays)),
      );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        16,
        12 + MediaQuery.of(context).padding.top,
        16,
        120 + MediaQuery.of(context).padding.bottom,
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Analytics',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Insights',
                style: theme.textTheme.headlineLargeEmphasized,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Range selector connected button group
        ConnectedButtonGroup<int>(
          selectedValue: _rangeDays,
          items: const [
            ConnectedGroupItem(value: 7, label: '7 days'),
            ConnectedGroupItem(value: 30, label: '30 days'),
            ConnectedGroupItem(value: 90, label: '90 days'),
          ],
          onSelected: (days) {
            controller.hapticSelection();
            setState(() => _rangeDays = days);
          },
        ),
        const SizedBox(height: 16),

        // HERO MOMENT #2: Editorial M3 Expressive Bento Grid
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(ExpressiveRadius.xlIncreased),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 96,
                height: 96,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    WavyCircularProgressIndicator(
                      value: overallRate,
                      size: 96,
                      strokeWidth: 7,
                      amplitude: 2.5,
                      color: scheme.primary,
                      trackColor:
                          scheme.onPrimaryContainer.withValues(alpha: 0.16),
                    ),
                    Text(
                      '$overallPct%',
                      style: theme.textTheme.titleLargeEmphasized?.copyWith(
                        color: scheme.onPrimaryContainer,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Consistency rate',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color:
                            scheme.onPrimaryContainer.withValues(alpha: 0.8),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      overallPct >= 80
                          ? 'Unstoppable rhythm'
                          : overallPct >= 50
                              ? 'Building momentum'
                              : 'Every day counts',
                      style: theme.textTheme.titleLargeEmphasized?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '$perfectDays perfect ${perfectDays == 1 ? 'day' : 'days'} in the last $_rangeDays days',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color:
                            scheme.onPrimaryContainer.withValues(alpha: 0.82),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _BentoTile(
                icon: Icons.local_fire_department_rounded,
                label: 'Best streak',
                value: '${controller.bestEverStreak}d',
                background: scheme.tertiaryContainer,
                foreground: scheme.onTertiaryContainer,
                shape: MaterialShapes.cookie7Sided,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _BentoTile(
                icon: Icons.task_alt_rounded,
                label: 'Check-ins',
                value: '${controller.totalCheckIns}',
                background: scheme.secondaryContainer,
                foreground: scheme.onSecondaryContainer,
                shape: MaterialShapes.clover4Leaf,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (topMood != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(ExpressiveRadius.outerGroup),
            ),
            child: Row(
              children: [
                MorphingShapeBadge(
                  polygon: MaterialShapes.softBurst,
                  color: scheme.primaryContainer,
                  size: 42,
                  child: Icon(
                    topMood.icon,
                    color: scheme.onPrimaryContainer,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Top mood ($_rangeDays days)',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        topMood.label,
                        style: theme.textTheme.titleMediumEmphasized,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 18),

        // Last 7 days expressive pill bar chart
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(
            'Weekly momentum',
            style: theme.textTheme.titleMediumEmphasized,
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(ExpressiveRadius.xl),
          ),
          child: SizedBox(
            height: 148,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final day = today.subtract(Duration(days: 6 - index));
                final value = controller.progressOn(day);
                final isToday = day == today;
                final barHeight = 14.0 + value * 88.0;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        '${(value * 100).round()}%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 9,
                          fontWeight:
                              isToday ? FontWeight.w800 : FontWeight.w500,
                          color: isToday
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 6),
                      AnimatedContainer(
                        duration: Duration(milliseconds: 350 + index * 40),
                        curve: Curves.easeOutBack,
                        width: 24,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: value >= 1.0
                              ? scheme.primary
                              : value > 0
                                  ? scheme.primary.withValues(alpha: 0.65)
                                  : scheme.surfaceContainerHighest,
                          borderRadius:
                              BorderRadius.circular(ExpressiveRadius.full),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _dayLetters[day.weekday - 1],
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight:
                              isToday ? FontWeight.w800 : FontWeight.w600,
                          color: isToday
                              ? scheme.onSurface
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Milestones horizontal gallery
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(
            'Milestones',
            style: theme.textTheme.titleMediumEmphasized,
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: milestones.map((m) {
              final accent = HabitPalette.harmonizedColorAt(m.colorIndex, scheme);
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Container(
                  width: 132,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: m.unlocked
                        ? scheme.surfaceContainer
                        : scheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(ExpressiveRadius.xl),
                    border: m.unlocked
                        ? Border.all(color: accent.withValues(alpha: 0.45))
                        : null,
                  ),
                  child: Column(
                    children: [
                      MorphingShapeBadge(
                        polygon: HabitPalette.shapeAt(m.shapeIndex),
                        color: m.unlocked
                            ? accent
                            : scheme.surfaceContainerHighest,
                        size: 52,
                        child: Icon(
                          HabitPalette.iconAt(m.iconIndex),
                          size: 24,
                          color: m.unlocked
                              ? Colors.white
                              : scheme.onSurfaceVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        m.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLargeEmphasized?.copyWith(
                          color: m.unlocked
                              ? scheme.onSurface
                              : scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        m.subtitle,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 20),

        // Per-habit breakdown
        Padding(
          padding: const EdgeInsets.only(left: 6, bottom: 8),
          child: Text(
            'By habit',
            style: theme.textTheme.titleMediumEmphasized,
          ),
        ),
        ...List.generate(sortedHabits.length, (index) {
          final habit = sortedHabits[index];
          final rate = habit.completionRate(today, _rangeDays);
          final pct = (rate * 100).round();
          final accent = HabitPalette.harmonizedColorAt(habit.colorIndex, scheme);

          return Padding(
            padding: EdgeInsets.only(
              bottom: index == sortedHabits.length - 1
                  ? 0
                  : ExpressiveRadius.groupGap,
            ),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: ExpressiveRadius.groupedCard(
                  isFirst: index == 0,
                  isLast: index == sortedHabits.length - 1,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      MorphingShapeBadge(
                        polygon: HabitPalette.shapeAt(habit.shapeIndex),
                        color: accent.withValues(alpha: 0.16),
                        size: 36,
                        child: Icon(
                          HabitPalette.iconAt(habit.iconIndex),
                          color: accent,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          habit.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '$pct%',
                        style: theme.textTheme.labelLargeEmphasized?.copyWith(
                          color: accent,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  WavyLinearProgressIndicator(
                    value: rate,
                    color: accent,
                    trackColor: scheme.surfaceContainerHighest,
                    height: 10,
                    strokeWidth: 4.5,
                    amplitude: 1.8,
                    animateWave: false,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _BentoTile extends StatelessWidget {
  const _BentoTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.background,
    required this.foreground,
    required this.shape,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color background;
  final Color foreground;
  final RoundedPolygon shape;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(ExpressiveRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MorphingShapeBadge(
            polygon: shape,
            color: foreground.withValues(alpha: 0.14),
            size: 40,
            child: Icon(icon, size: 20, color: foreground),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: theme.textTheme.displaySmallEmphasized?.copyWith(
              color: foreground,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: foreground.withValues(alpha: 0.85),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
