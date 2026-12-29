import 'package:material_ui/material_ui.dart';

import '../models/habit.dart';
import '../theme/habit_palette.dart';
import 'expressive_components.dart';
import 'wavy_progress_indicator.dart';

/// Material 3 Expressive segmented habit card featuring a morphing shape badge,
/// inline 7-day dot strip, streak pill, and countable wavy progress support.
class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.date,
    required this.today,
    required this.isFirst,
    required this.isLast,
    required this.onTapCard,
    required this.onPrimaryAction,
    this.onDecrement,
    this.weekStartsMonday = true,
  });

  final Habit habit;
  final DateTime date;
  final DateTime today;
  final bool isFirst;
  final bool isLast;
  final VoidCallback onTapCard;
  final VoidCallback onPrimaryAction;
  final VoidCallback? onDecrement;
  final bool weekStartsMonday;

  static const List<String> _weekdayInitials = [
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final accent = HabitPalette.harmonizedColorAt(habit.colorIndex, scheme);
    final icon = HabitPalette.iconAt(habit.iconIndex);
    final isDone = habit.isCompletedOn(date);
    final isFrozen = habit.isFrozenOn(date);
    final count = habit.countOn(date);
    final progress = habit.progressOn(date);
    final streak = habit.currentStreak(today);
    final lastSeven = habit.lastSevenDaysStatus(date);
    final startDay = dateOnly(date).subtract(const Duration(days: 6));

    final borderRadius = ExpressiveRadius.groupedCard(
      isFirst: isFirst,
      isLast: isLast,
    );

    final badgePolygon = isDone
        ? HabitPalette.shapeAt(habit.shapeIndex)
        : (isFrozen ? MaterialShapes.gem : MaterialShapes.square);

    final badgeColor = isDone
        ? accent
        : isFrozen
            ? scheme.tertiaryContainer
            : accent.withValues(alpha: 0.14);

    final iconColor = isDone
        ? Colors.white
        : isFrozen
            ? scheme.onTertiaryContainer
            : accent;

    final cardColor = isDone
        ? scheme.surfaceContainer
        : scheme.surfaceContainerLow;

    return Material(
      color: cardColor,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        borderRadius: borderRadius,
        onTap: onTapCard,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SpringPress(
                    onTap: onPrimaryAction,
                    child: MorphingShapeBadge(
                      polygon: badgePolygon,
                      color: badgeColor,
                      size: 50,
                      rotationRadians: isDone ? 0.16 : 0,
                      child: Icon(
                        isFrozen ? Icons.ac_unit_rounded : icon,
                        color: iconColor,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                habit.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMediumEmphasized
                                    ?.copyWith(
                                  color: isDone
                                      ? scheme.onSurfaceVariant
                                      : scheme.onSurface,
                                  decoration: isDone
                                      ? TextDecoration.lineThrough
                                      : null,
                                  decorationColor: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (habit.cue.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            habit.cue,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 10,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _StreakPill(
                              streak: streak,
                              accent: accent,
                              isFrozen: isFrozen,
                            ),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(7, (index) {
                                final completed = lastSeven[index];
                                final day = startDay.add(Duration(days: index));
                                final isAnchor = index == 6;
                                final frozenDot = habit.isFrozenOn(day);
                                final label = _weekdayInitials[day.weekday - 1];
                                return Padding(
                                  padding: const EdgeInsets.only(right: 4),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AnimatedContainer(
                                        duration:
                                            const Duration(milliseconds: 240),
                                        width: isAnchor ? 11 : 9,
                                        height: isAnchor ? 11 : 9,
                                        decoration: BoxDecoration(
                                          color: completed
                                              ? accent
                                              : frozenDot
                                                  ? scheme.tertiary
                                                  : scheme
                                                      .surfaceContainerHighest,
                                          borderRadius: BorderRadius.circular(
                                            completed ? 3.5 : 10,
                                          ),
                                          border: isAnchor &&
                                                  !completed &&
                                                  !frozenDot
                                              ? Border.all(
                                                  color: accent,
                                                  width: 1.6,
                                                )
                                              : null,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        label,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                          fontSize: 9,
                                          fontWeight: isAnchor
                                              ? FontWeight.w800
                                              : FontWeight.w500,
                                          color: isAnchor
                                              ? scheme.onSurface
                                              : scheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  _ActionControl(
                    habit: habit,
                    count: count,
                    isDone: isDone,
                    isFrozen: isFrozen,
                    accent: accent,
                    onPrimaryAction: onPrimaryAction,
                    onDecrement: onDecrement,
                  ),
                ],
              ),
              if (habit.isCountable) ...[
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: WavyLinearProgressIndicator(
                        value: progress,
                        color: accent,
                        trackColor: scheme.surfaceContainerHighest,
                        height: 10,
                        strokeWidth: 4.5,
                        amplitude: 1.8,
                        wavelength: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '$count / ${habit.targetPerDay}',
                      style: theme.textTheme.labelMediumEmphasized?.copyWith(
                        color: isDone ? accent : scheme.onSurfaceVariant,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionControl extends StatelessWidget {
  const _ActionControl({
    required this.habit,
    required this.count,
    required this.isDone,
    required this.isFrozen,
    required this.accent,
    required this.onPrimaryAction,
    this.onDecrement,
  });

  final Habit habit;
  final int count;
  final bool isDone;
  final bool isFrozen;
  final Color accent;
  final VoidCallback onPrimaryAction;
  final VoidCallback? onDecrement;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    if (habit.isCountable) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (count > 0 && onDecrement != null) ...[
            IconButton.filledTonal(
              onPressed: onDecrement,
              tooltip: 'Decrease ${habit.title}',
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints.tightFor(width: 34, height: 34),
              padding: EdgeInsets.zero,
              icon: const Icon(Icons.remove_rounded, size: 18),
            ),
            const SizedBox(width: 4),
          ],
          Semantics(
            button: true,
            label: isDone
                ? 'Reset ${habit.title}'
                : 'Add progress to ${habit.title}',
            child: SpringPress(
              onTap: onPrimaryAction,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutBack,
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: isDone
                      ? accent
                      : scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(
                    isDone ? ExpressiveRadius.md : ExpressiveRadius.full,
                  ),
                ),
                child: Icon(
                  isDone ? Icons.check_rounded : Icons.add_rounded,
                  color: isDone
                      ? Colors.white
                      : scheme.onSecondaryContainer,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Semantics(
      button: true,
      checked: isDone,
      label: isDone
          ? 'Mark ${habit.title} incomplete'
          : 'Mark ${habit.title} complete',
      child: SpringPress(
        onTap: onPrimaryAction,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutBack,
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: isDone
                ? accent
                : isFrozen
                    ? scheme.tertiaryContainer
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(
              isDone ? ExpressiveRadius.md : ExpressiveRadius.full,
            ),
            border: isDone || isFrozen
                ? null
                : Border.all(
                    color: scheme.outline,
                    width: 2,
                  ),
          ),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (child, animation) =>
                ScaleTransition(scale: animation, child: child),
            child: isDone
                ? const Icon(
                    Icons.check_rounded,
                    key: ValueKey('checked'),
                    color: Colors.white,
                    size: 26,
                  )
                : isFrozen
                    ? Icon(
                        Icons.ac_unit_rounded,
                        key: const ValueKey('frozen'),
                        color: scheme.onTertiaryContainer,
                        size: 20,
                      )
                    : const SizedBox.shrink(key: ValueKey('empty')),
          ),
        ),
      ),
    );
  }
}

class _StreakPill extends StatelessWidget {
  const _StreakPill({
    required this.streak,
    required this.accent,
    required this.isFrozen,
  });

  final int streak;
  final Color accent;
  final bool isFrozen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final active = streak > 0;

    final bg = isFrozen
        ? scheme.tertiaryContainer
        : active
            ? accent.withValues(alpha: 0.14)
            : scheme.surfaceContainerHighest;

    final fg = isFrozen
        ? scheme.onTertiaryContainer
        : active
            ? accent
            : scheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(ExpressiveRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isFrozen
                ? Icons.ac_unit_rounded
                : Icons.local_fire_department_rounded,
            size: 13,
            color: fg,
          ),
          const SizedBox(width: 3),
          Text(
            isFrozen
                ? 'Paused'
                : streak == 1
                    ? '1 day'
                    : '$streak days',
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: fg,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
